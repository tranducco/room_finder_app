import 'dart:convert';

import '../navigation/web_session_storage.dart';
import 'smart_search_utils.dart';

/// Quản lý lịch sử tìm kiếm gần đây (tối đa 8 từ khóa) trên cả Web & Mobile/Test.
class SearchHistoryService {
  const SearchHistoryService._();

  static const String _storageKey = 'trotot_recent_search_history_v1';
  static const int maxEntries = 8;

  static List<String> getHistory() {
    try {
      final raw = WebSessionStorage.getItem(_storageKey);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .take(maxEntries)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static void addQuery(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    final normNew = SmartSearchUtils.normalizeVietnamese(trimmed);
    final current = getHistory()
        .where((q) => SmartSearchUtils.normalizeVietnamese(q) != normNew)
        .toList();
    final updated = [trimmed, ...current].take(maxEntries).toList();
    WebSessionStorage.setItem(_storageKey, jsonEncode(updated));
  }

  static void removeQuery(String query) {
    final normTarget = SmartSearchUtils.normalizeVietnamese(query);
    final updated = getHistory()
        .where((q) => SmartSearchUtils.normalizeVietnamese(q) != normTarget)
        .toList();
    WebSessionStorage.setItem(_storageKey, jsonEncode(updated));
  }

  static void clearAll() {
    WebSessionStorage.removeItem(_storageKey);
  }
}
