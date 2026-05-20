import 'platform_storage.dart';

/// Stub implementation for non-web platforms
class PlatformStorageImpl implements PlatformStorage {
  final Map<String, String> _storage = {};

  @override
  String? getItem(String key) => _storage[key];

  @override
  void setItem(String key, String value) => _storage[key] = value;

  @override
  void removeItem(String key) => _storage.remove(key);
}

final platformStorage = PlatformStorageImpl();