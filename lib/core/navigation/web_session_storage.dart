import 'dart:convert';

import 'web_session_storage_stub.dart'
    if (dart.library.js_interop) 'web_session_storage_web.dart' as platform;

/// Trạng thái phiên tìm kiếm được lưu trong `sessionStorage` theo từng URL tìm kiếm.
class SearchViewSnapshot {
  final double scrollOffset;
  final String? anchorRoomId;
  final int? anchorIndex;
  final int page; // 1-based
  final bool onlyVip;
  final bool isGridView;
  final int savedAtMs;

  const SearchViewSnapshot({
    required this.scrollOffset,
    this.anchorRoomId,
    this.anchorIndex,
    this.page = 1,
    this.onlyVip = false,
    this.isGridView = false,
    required this.savedAtMs,
  });

  Map<String, dynamic> toJson() => {
        'scrollOffset': scrollOffset,
        if (anchorRoomId != null) 'anchorRoomId': anchorRoomId,
        if (anchorIndex != null) 'anchorIndex': anchorIndex,
        'page': page,
        'onlyVip': onlyVip,
        'isGridView': isGridView,
        'savedAtMs': savedAtMs,
      };

  factory SearchViewSnapshot.fromJson(Map<String, dynamic> json) {
    return SearchViewSnapshot(
      scrollOffset: (json['scrollOffset'] as num?)?.toDouble() ?? 0.0,
      anchorRoomId: json['anchorRoomId'] as String?,
      anchorIndex: (json['anchorIndex'] as num?)?.toInt(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      onlyVip: json['onlyVip'] as bool? ?? false,
      isGridView: json['isGridView'] as bool? ?? false,
      savedAtMs: (json['savedAtMs'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Quản lý `sessionStorage` và `Browser History` an toàn trên cả Web và Mobile/Test.
class WebSessionStorage {
  const WebSessionStorage._();

  static const String _searchPrefix = 'trotot_search_state:';
  static const String _authReturnToKey = 'trotot_auth_return_to';

  static String? getItem(String key) => platform.getItem(key);

  static void setItem(String key, String value) => platform.setItem(key, value);

  static void removeItem(String key) => platform.removeItem(key);

  static void saveSearchSnapshot(
    String searchRouteUri,
    SearchViewSnapshot snapshot,
  ) {
    final key = '$_searchPrefix$searchRouteUri';
    setItem(key, jsonEncode(snapshot.toJson()));
  }

  static SearchViewSnapshot? loadSearchSnapshot(String searchRouteUri) {
    final raw = getItem('$_searchPrefix$searchRouteUri');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SearchViewSnapshot.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  static void saveAuthReturnTo(String? routeUri) {
    if (routeUri == null || routeUri.isEmpty) {
      removeItem(_authReturnToKey);
      return;
    }
    setItem(_authReturnToKey, routeUri);
  }

  static String? takeAuthReturnTo() {
    final val = getItem(_authReturnToKey);
    removeItem(_authReturnToKey);
    return val;
  }

  /// Cập nhật URL hiện tại trên thanh địa chỉ trình duyệt mà không tạo bản ghi history trùng lặp.
  static void replaceBrowserUrl(String routePath) =>
      platform.replaceBrowserUrl(routePath);

  /// Đọc đường dẫn hiện tại từ trình duyệt (bỏ dấu `#` nếu dùng hash routing).
  static String? currentBrowserRoute() => platform.currentBrowserRoute();
}
