/**
 * Shared Gemini AI proxy helpers used by both Firebase Cloud Functions
 * and the standalone Express payment/AI server.
 */

export interface GeminiContentPart {
  role: "user" | "model";
  parts: Array<{ text: string }>;
}

export function normalizeGeminiModel(rawModel?: string): string {
  if (!rawModel || !rawModel.trim()) {
    return "gemini-flash-latest";
  }
  const s = rawModel.trim().toLowerCase();
  if (
    s.includes("flash-lite-latest") ||
    (s.includes("latest") && s.includes("lite")) ||
    s.includes("3.1")
  ) {
    return "gemini-flash-lite-latest";
  }
  if (
    s === "gemini-flash-latest" ||
    s === "latest" ||
    s === "flash" ||
    s === "gemini-flash"
  ) {
    return "gemini-flash-latest";
  }
  if (s.includes("3.8")) {
    return "gemini-3.8-flash";
  }
  if (s.includes("3.6")) {
    return "gemini-3.6-flash";
  }
  if (s.includes("3.5")) {
    return s.includes("lite") ? "gemini-3.5-flash-lite" : "gemini-3.5-flash";
  }
  if (s.includes("2.5")) {
    return s.includes("lite") ? "gemini-2.5-flash-lite" : "gemini-2.5-flash";
  }
  if (s.startsWith("gemini-")) {
    if (s.includes("1.5") || s.includes("2.0")) {
      return "gemini-flash-latest";
    }
    return s;
  }
  return "gemini-flash-latest";
}

let _cachedFsApiKey = "";
let _cachedFsApiKeyAt = 0;
const API_KEY_CACHE_TTL_MS = 60 * 1000;

export async function getServerGeminiApiKey(
  db: any,
  onWarn?: (err: unknown) => void
): Promise<{
  apiKey: string;
  source: "env" | "firestore_secret" | "none";
}> {
  const envKey = process.env.GEMINI_API_KEY?.trim();
  if (envKey) {
    return { apiKey: envKey, source: "env" };
  }
  const now = Date.now();
  if (_cachedFsApiKey && now - _cachedFsApiKeyAt < API_KEY_CACHE_TTL_MS) {
    return { apiKey: _cachedFsApiKey, source: "firestore_secret" };
  }
  try {
    const secretDoc = await db.collection("system_secrets").doc("ai_config").get();
    const fsKey = (secretDoc.data()?.apiKey as string | undefined)?.trim();
    if (fsKey) {
      _cachedFsApiKey = fsKey;
      _cachedFsApiKeyAt = now;
      return { apiKey: fsKey, source: "firestore_secret" };
    }
  } catch (err) {
    if (onWarn) {
      onWarn(err);
    }
  }
  return { apiKey: "", source: "none" };
}

export async function invokeSingleGeminiModel(params: {
  apiKey: string;
  model: string;
  contents: GeminiContentPart[];
  systemInstruction?: string;
  temperature?: number;
  responseMimeType?: string;
  maxOutputTokens?: number;
  disableThinking?: boolean;
  timeoutMs: number;
}): Promise<{ ok: boolean; status: number; text?: string; error?: string }> {
  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
    params.model
  )}:generateContent?key=${encodeURIComponent(params.apiKey)}`;

  const shouldDisableThinking =
    params.disableThinking !== false &&
    (params.model.includes("2.5") || params.model.includes("flash"));

  const generationConfig: Record<string, any> = {
    temperature: typeof params.temperature === "number" ? params.temperature : 0.5,
    maxOutputTokens: params.maxOutputTokens ?? (params.responseMimeType ? 256 : 700),
    ...(params.responseMimeType ? { responseMimeType: params.responseMimeType } : {}),
    ...(shouldDisableThinking ? { thinkingConfig: { thinkingBudget: 0 } } : {}),
  };

  const payload: Record<string, any> = {
    contents: params.contents,
    generationConfig,
  };

  if (params.systemInstruction && params.systemInstruction.trim()) {
    payload.systemInstruction = {
      parts: [{ text: params.systemInstruction.trim() }],
    };
  }

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), params.timeoutMs);

  try {
    const response = await fetch(endpoint, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
      signal: controller.signal,
    });
    const rawText = await response.text();
    let json: any = null;
    try {
      json = JSON.parse(rawText);
    } catch {
      return {
        ok: false,
        status: response.status,
        error: `Non-JSON response (HTTP ${response.status})`,
      };
    }

    if (!response.ok) {
      const msg = json?.error?.message || `HTTP ${response.status}`;
      // Nếu model không hỗ trợ thinkingConfig -> retry ngay không gửi thinkingConfig
      if (
        response.status === 400 &&
        shouldDisableThinking &&
        msg.toLowerCase().includes("thinking")
      ) {
        return invokeSingleGeminiModel({
          ...params,
          disableThinking: false,
        });
      }
      return { ok: false, status: response.status, error: msg };
    }

    const parts = json?.candidates?.[0]?.content?.parts;
    const text = Array.isArray(parts)
      ? parts
          .map((p: any) => (typeof p?.text === "string" ? p.text : ""))
          .join("")
          .trim()
      : "";

    if (!text) {
      return { ok: false, status: response.status, error: "Empty candidate response" };
    }
    return { ok: true, status: response.status, text };
  } catch (err: any) {
    return {
      ok: false,
      status: 0,
      error: err?.name === "AbortError" ? "Request timeout" : err?.message || "Fetch error",
    };
  } finally {
    clearTimeout(timer);
  }
}

const _unsupportedModelsCache = new Map<string, number>();
const UNSUPPORTED_MODEL_TTL_MS = 30 * 60 * 1000;

export async function callGeminiRestWithFallback(params: {
  apiKey: string;
  modelName?: string;
  contents: GeminiContentPart[];
  systemInstruction?: string;
  temperature?: number;
  responseMimeType?: string;
  timeoutMs?: number;
}): Promise<{ text: string; modelUsed: string }> {
  const timeoutMs = params.timeoutMs ?? 6500;
  const primary = normalizeGeminiModel(params.modelName);
  const candidates = Array.from(
    new Set([
      primary,
      "gemini-flash-lite-latest",
      "gemini-2.5-flash-lite",
      "gemini-flash-latest",
      "gemini-2.5-flash",
    ])
  );

  let lastError = "Không thể kết nối đến Google Gemini API";
  let hadNotFound = false;
  const now = Date.now();

  for (const model of candidates) {
    const cachedDeadAt = _unsupportedModelsCache.get(model);
    if (cachedDeadAt && now - cachedDeadAt < UNSUPPORTED_MODEL_TTL_MS) {
      hadNotFound = true;
      continue;
    }
    const result = await invokeSingleGeminiModel({
      apiKey: params.apiKey,
      model,
      contents: params.contents,
      systemInstruction: params.systemInstruction,
      temperature: params.temperature,
      responseMimeType: params.responseMimeType,
      timeoutMs,
    });
    if (result.ok && result.text) {
      return { text: result.text, modelUsed: model };
    }
    if (result.status === 404 || (result.error && result.error.toLowerCase().includes("not found"))) {
      hadNotFound = true;
      _unsupportedModelsCache.set(model, Date.now());
    }
    lastError = `[${model}] ${result.error || "Unknown error"}`;
  }

  if (hadNotFound) {
    try {
      const listRes = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models?key=${encodeURIComponent(
          params.apiKey
        )}`
      );
      if (listRes.ok) {
        const listJson = (await listRes.json()) as any;
        const models: any[] = Array.isArray(listJson?.models) ? listJson.models : [];
        const matched = models.find((m) => {
          const name = String(m?.name || "").toLowerCase();
          const methods: string[] = Array.isArray(m?.supportedGenerationMethods)
            ? m.supportedGenerationMethods
            : [];
          return name.includes("flash") && methods.includes("generateContent");
        });
        if (matched?.name) {
          const discoveredModel = String(matched.name).replace(/^models\//, "");
          const retry = await invokeSingleGeminiModel({
            apiKey: params.apiKey,
            model: discoveredModel,
            contents: params.contents,
            systemInstruction: params.systemInstruction,
            temperature: params.temperature,
            responseMimeType: params.responseMimeType,
            timeoutMs,
          });
          if (retry.ok && retry.text) {
            return { text: retry.text, modelUsed: discoveredModel };
          }
          lastError = `[${discoveredModel}] ${retry.error || "Unknown error"}`;
        }
      }
    } catch {
      // ignore discovery error
    }
  }

  throw new Error(lastError);
}

const DAILY_AI_LIMIT = 50;

function computeEndOfDay(date: Date): Date {
  const end = new Date(
    date.getFullYear(),
    date.getMonth(),
    date.getDate(),
    23,
    59,
    59,
    999
  );
  if (end.getTime() <= date.getTime() + 60 * 1000) {
    return new Date(
      date.getFullYear(),
      date.getMonth(),
      date.getDate() + 1,
      23,
      59,
      59,
      999
    );
  }
  return end;
}

/**
 * Kiểm tra tài khoản không bị blocked và kiểm soát quota 50 lượt/ngày phía Server
 * để chống bypass Flutter Client gọi thẳng HTTP POST /aiChatProxy.
 */
export async function enforceAiProxyAccessAndQuota(params: {
  db: any;
  firestoreAdmin: {
    Timestamp: { fromDate(date: Date): unknown };
    FieldValue: { serverTimestamp(): unknown };
  };
  uid: string;
  isIntentMode: boolean;
}): Promise<{ allowed: boolean; status: number; message?: string }> {
  const { db, firestoreAdmin, uid, isIntentMode } = params;

  const userRef = db.collection("users").doc(uid);
  const limitRef = db.collection("api_limits").doc(uid);
  return db.runTransaction(async (tx: any) => {
    const [userSnap, snap] = await Promise.all([tx.get(userRef), tx.get(limitRef)]);
    if (userSnap.exists && userSnap.data()?.status === "blocked") {
      return {
        allowed: false,
        status: 403,
        message: "Tài khoản của bạn đã bị khóa.",
      };
    }
    const now = new Date();
    const nextResetDate = computeEndOfDay(now);
    const nextResetTs = firestoreAdmin.Timestamp.fromDate(nextResetDate);

    if (!snap.exists) {
      tx.set(limitRef, {
        userId: uid,
        requestCount: 1,
        resetAt: nextResetTs,
        serverChatCount: isIntentMode ? 0 : 1,
        serverIntentCount: isIntentMode ? 1 : 0,
        serverResetAt: nextResetTs,
        updatedAt: firestoreAdmin.FieldValue.serverTimestamp(),
      });
      return { allowed: true, status: 200 };
    }

    const data = snap.data() || {};
    const clientResetDate: Date | null = data.resetAt?.toDate?.() || null;
    const serverResetDate: Date | null =
      data.serverResetAt?.toDate?.() || clientResetDate;

    const clientCount =
      clientResetDate && now <= clientResetDate
        ? Number(data.requestCount || 0)
        : 0;
    const needServerReset = !serverResetDate || now > serverResetDate;
    const chatCount = needServerReset ? 0 : Number(data.serverChatCount || 0);
    const intentCount = needServerReset
      ? 0
      : Number(data.serverIntentCount || 0);

    // Client tăng requestCount lên tối đa 50 trước khi gọi proxy; nếu > 50 hoặc server count >= 50 thì chặn
    if (
      clientCount > DAILY_AI_LIMIT ||
      (!isIntentMode && chatCount >= DAILY_AI_LIMIT) ||
      (isIntentMode && intentCount >= DAILY_AI_LIMIT)
    ) {
      return {
        allowed: false,
        status: 429,
        message: `Bạn đã đạt giới hạn ${DAILY_AI_LIMIT} lượt hỏi AI hôm nay. Vui lòng quay lại vào ngày mai!`,
      };
    }

    const updates: Record<string, unknown> = {
      userId: uid,
      serverChatCount: isIntentMode ? chatCount : chatCount + 1,
      serverIntentCount: isIntentMode ? intentCount + 1 : intentCount,
      updatedAt: firestoreAdmin.FieldValue.serverTimestamp(),
    };
    if (needServerReset) {
      updates.serverResetAt = nextResetTs;
    }
    tx.set(limitRef, updates, { merge: true });
    return { allowed: true, status: 200 };
  });
}
