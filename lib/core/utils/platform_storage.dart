import 'platform_storage_stub.dart' if (dart.library.html) 'platform_storage_web.dart';

/// Platform-specific storage service
abstract class PlatformStorage {
  String? getItem(String key);
  void setItem(String key, String value);
  void removeItem(String key);
}

/// Get platform-specific storage implementation
PlatformStorage getPlatformStorage() => platformStorage;