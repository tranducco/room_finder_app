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
    web.window.history.replaceState(null, '', '#$normalized');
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
