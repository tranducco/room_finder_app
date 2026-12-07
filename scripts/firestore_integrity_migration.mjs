#!/usr/bin/env node
/**
 * Script kiểm tra toàn vẹn & chuẩn hóa quan hệ 16 collection Cloud Firestore (Trọ Tốt).
 *
 * Mặc định chạy ở chế độ DRY RUN (chỉ đọc, KHÔNG ghi/xóa bất kỳ dữ liệu thật nào).
 * Cách dùng:
 *   node scripts/firestore_integrity_migration.mjs --dry-run
 *   node scripts/firestore_integrity_migration.mjs --backup --dry-run
 *   node scripts/firestore_integrity_migration.mjs --backup --execute   (CHỈ chạy sau khi đã xác nhận)
 */

import fs from "fs";
import path from "path";
import process from "process";
import { createRequire } from "module";

const require = createRequire(import.meta.url);
let admin;
try {
  admin = require("../functions/node_modules/firebase-admin");
} catch {
  admin = require("firebase-admin");
}

const args = new Set(process.argv.slice(2));
const isExecute = args.has("--execute");
const doBackup = args.has("--backup") || isExecute;
const showHelp = args.has("--help") || args.has("-h");

const COLLECTIONS_16 = [
  "api_limits",
  "bookings",
  "chat_histories",
  "direct_chats",
  "favorites",
  "notifications",
  "package_orders",
  "package_plans",
  "payment_transactions",
  "reports",
  "reviews",
  "room_promotions",
  "rooms",
  "system_secrets",
  "system_settings",
  "users",
];

if (showHelp) {
  console.log(`
Trọ Tốt Firestore Integrity Audit & Safe Migration (16 Collections)
  --dry-run   Kiểm tra dữ liệu mồ côi, trùng lặp & sai lệch (chỉ đọc, mặc định)
  --backup    Xuất bản sao lưu JSON toàn bộ 16 collection vào thư mục backups/
  --execute   Thực thi chuẩn hóa an toàn (chỉ dọn favorites mồ côi/trùng & xóa apiKey rò rỉ)
`);
  process.exit(0);
}

const hasCreds =
  Boolean(process.env.GOOGLE_APPLICATION_CREDENTIALS) ||
  Boolean(process.env.FIRESTORE_EMULATOR_HOST);

if (!hasCreds) {
  console.error(
    "[INFO] Chưa phát hiện GOOGLE_APPLICATION_CREDENTIALS hoặc FIRESTORE_EMULATOR_HOST.\n" +
      "Để chạy kiểm tra/backup trên Firebase thật (chỉ đọc với --dry-run), hãy đặt biến môi trường:\n" +
      '  $env:GOOGLE_APPLICATION_CREDENTIALS="C:\\path\\to\\service-account.json"\n' +
      "  node scripts/firestore_integrity_migration.mjs --backup --dry-run"
  );
  process.exit(0);
}

if (!admin.apps.length) {
  admin.initializeApp();
}
const db = admin.firestore();

async function backupAll(dataByCol) {
  const stamp = new Date().toISOString().replace(/[:.]/g, "-");
  const outDir = path.resolve("backups");
  fs.mkdirSync(outDir, { recursive: true });
  const outFile = path.join(outDir, `firestore-backup-${stamp}.json`);
  fs.writeFileSync(outFile, JSON.stringify(dataByCol, null, 2), "utf8");
  console.log(`[BACKUP] Đã lưu bản sao lưu tại: ${outFile}`);
}

async function runAuditAndMigration() {
  console.log("=".repeat(72));
  console.log(
    `CHẾ ĐỘ: ${isExecute ? "EXECUTE (CÓ GHI DỮ LIỆU)" : "DRY RUN (CHỈ ĐỌC - AN TOÀN)"}`
  );
  console.log("=".repeat(72));

  const snapshotMap = {};
  const dataByCol = {};

  for (const col of COLLECTIONS_16) {
    const snap = await db.collection(col).get();
    snapshotMap[col] = snap;
    dataByCol[col] = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    console.log(`  • ${col.padEnd(22)}: ${snap.size} documents`);
  }

  if (doBackup) {
    await backupAll(dataByCol);
  }

  const userIds = new Set(snapshotMap.users.docs.map((d) => d.id));
  const roomIds = new Set(snapshotMap.rooms.docs.map((d) => d.id));
  const orderIds = new Set(snapshotMap.package_orders.docs.map((d) => d.id));

  const issues = {
    orphanRoomsOwner: [],
    orphanBookings: [],
    orphanFavorites: [],
    duplicateFavorites: [],
    orphanReviews: [],
    orphanDirectChats: [],
    orphanTransactions: [],
    expiredActivePromotions: [],
    leakedApiKeyInSettings: false,
  };

  // 1. Kiểm tra rooms.ownerId
  for (const doc of snapshotMap.rooms.docs) {
    const ownerId = doc.data().ownerId;
    if (!ownerId || !userIds.has(ownerId)) {
      issues.orphanRoomsOwner.push({ roomId: doc.id, ownerId });
    }
  }

  // 2. Kiểm tra bookings
  for (const doc of snapshotMap.bookings.docs) {
    const d = doc.data();
    if (!roomIds.has(d.roomId) || !userIds.has(d.userId) || !userIds.has(d.ownerId)) {
      issues.orphanBookings.push({
        bookingId: doc.id,
        roomId: d.roomId,
        userId: d.userId,
        ownerId: d.ownerId,
      });
    }
  }

  // 3. Kiểm tra favorites (mồ côi + trùng lặp)
  const seenFavPairs = new Map();
  for (const doc of snapshotMap.favorites.docs) {
    const d = doc.data();
    const pairKey = `${d.userId}_${d.roomId}`;
    if (!userIds.has(d.userId) || !roomIds.has(d.roomId)) {
      issues.orphanFavorites.push({ favId: doc.id, userId: d.userId, roomId: d.roomId });
    } else if (seenFavPairs.has(pairKey)) {
      issues.duplicateFavorites.push({ duplicateId: doc.id, pairKey });
    } else {
      seenFavPairs.set(pairKey, doc);
    }
  }

  // 4. Kiểm tra reviews
  for (const doc of snapshotMap.reviews.docs) {
    const d = doc.data();
    if (!roomIds.has(d.roomId) || !userIds.has(d.userId)) {
      issues.orphanReviews.push({ reviewId: doc.id, roomId: d.roomId, userId: d.userId });
    }
  }

  // 5. Kiểm tra direct_chats
  for (const doc of snapshotMap.direct_chats.docs) {
    const d = doc.data();
    if (!roomIds.has(d.roomId) || !userIds.has(d.tenantId) || !userIds.has(d.ownerId)) {
      issues.orphanDirectChats.push({ chatId: doc.id, roomId: d.roomId });
    }
  }

  // 6. Kiểm tra payment_transactions
  for (const doc of snapshotMap.payment_transactions.docs) {
    const d = doc.data();
    if (!orderIds.has(d.orderId)) {
      issues.orphanTransactions.push({ transDocId: doc.id, orderId: d.orderId });
    }
  }

  // 7. Kiểm tra room_promotions hết hạn vẫn đang 'active'
  const nowMs = Date.now();
  for (const doc of snapshotMap.room_promotions.docs) {
    const d = doc.data();
    const expMs = d.expiresAt?.toMillis?.() ?? 0;
    if (d.status === "active" && expMs > 0 && expMs <= nowMs) {
      issues.expiredActivePromotions.push({ roomId: doc.id, expiresAt: new Date(expMs).toISOString() });
    }
  }

  // 8. Kiểm tra system_settings không chứa apiKey
  for (const doc of snapshotMap.system_settings.docs) {
    if ("apiKey" in doc.data()) {
      issues.leakedApiKeyInSettings = true;
    }
  }

  console.log("\n[KẾT QUẢ KIỂM TRA TOÀN VẸN]");
  console.log(JSON.stringify(issues, null, 2));

  if (!isExecute) {
    console.log("\n[DRY RUN] Hoàn tất kiểm tra. Không có dữ liệu nào bị thay đổi.");
    return;
  }

  // Chỉ thực thi khi truyền cờ --execute tường minh:
  // Chuẩn hóa favorites trùng/mồ côi và xóa apiKey thừa khỏi system_settings nếu có
  const batch = db.batch();
  let ops = 0;

  for (const item of issues.orphanFavorites) {
    if (ops < 450) {
      batch.delete(db.collection("favorites").doc(item.favId));
      ops++;
    }
  }
  for (const dup of issues.duplicateFavorites) {
    if (ops < 450) {
      batch.delete(db.collection("favorites").doc(dup.duplicateId));
      ops++;
    }
  }
  if (issues.leakedApiKeyInSettings && ops < 450) {
    batch.update(db.collection("system_settings").doc("ai_knowledge"), {
      apiKey: admin.firestore.FieldValue.delete(),
    });
    ops++;
  }

  if (ops > 0) {
    await batch.commit();
    console.log(`\n[EXECUTE] Đã chuẩn hóa an toàn ${ops} thao tác.`);
  } else {
    console.log("\n[EXECUTE] Không có dữ liệu nào cần sửa.");
  }
}

runAuditAndMigration().catch((err) => {
  console.error("Lỗi migration:", err);
  process.exit(1);
});
