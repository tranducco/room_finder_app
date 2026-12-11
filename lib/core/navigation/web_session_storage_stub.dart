final Map<String, String> _memoryStorage = {};

String? getItem(String key) => _memoryStorage[key];

void setItem(String key, String value) {
  _memoryStorage[key] = value;
}

void removeItem(String key) {
  _memoryStorage.remove(key);
}

void replaceBrowserUrl(String routePath) {}

String? currentBrowserRoute() => null;
