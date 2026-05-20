import 'dart:html' as html;
import 'platform_storage.dart';

/// Web implementation using sessionStorage
class PlatformStorageImpl implements PlatformStorage {
  @override
  String? getItem(String key) {
    try {
      return html.window.sessionStorage[key];
    } catch (e) {
      return null;
    }
  }

  @override
  void setItem(String key, String value) {
    try {
      html.window.sessionStorage[key] = value;
    } catch (e) {
    }
  }

  @override
  void removeItem(String key) {
    try {
      html.window.sessionStorage.remove(key);
    } catch (e) {
    }
  }
}

final platformStorage = PlatformStorageImpl();