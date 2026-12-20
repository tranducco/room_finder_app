import 'package:web/web.dart' as web;

String? getItem(String key) {
  try {
    return web.window.sessionStorage.getItem(key);
  } catch (_) {
    return null;
  }
}

void setItem(String key, String value) {
  try {
    web.window.sessionStorage.setItem(key, value);
  } catch (_) {}
}

void removeItem(String key) {
  try {
    web.window.sessionStorage.removeItem(key);
  } catch (_) {}
}

void replaceBrowserUrl(String routePath) {
  try {
    final normalized = routePath.startsWith('/') ? routePath : '/$routePath';
    if (currentBrowserRoute() == normalized) return;
    // Giữ nguyên `history.state` để không làm hỏng đối tượng `{serialCount}` của Flutter Web
    // khi người dùng nhấn nút Back/Forward của trình duyệt.
    web.window.history.replaceState(
      web.window.history.state,
      '',
      '#$normalized',
    );
  } catch (_) {}
}

String? currentBrowserRoute() {
  try {
    final hash = web.window.location.hash;
    if (hash.startsWith('#/')) {
      return hash.substring(1);
    }
    final path = web.window.location.pathname;
    final search = web.window.location.search;
    if (path.isNotEmpty && path != '/') {
      return '$path$search';
    }
    return '/';
  } catch (_) {
    return null;
  }
}
