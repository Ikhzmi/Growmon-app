import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import '../errors/app_exception.dart';
import 'cache_keys.dart';

/// Wrapper Hive dengan TTL (Time-To-Live) support
/// Setiap entry disimpan bersama metadata expiry timestamp
class HiveCacheService {
  HiveCacheService._();

  static HiveCacheService? _instance;
  static HiveCacheService get instance => _instance ??= HiveCacheService._();

  // Internal key constants
  static const String _dataSuffix = '_data';
  static const String _expirySuffix = '_expiry';

  Box<dynamic>? _getBox(String boxName) {
    try {
      return Hive.box(boxName);
    } catch (_) {
      return null;
    }
  }

  /// Simpan data ke cache dengan TTL opsional
  Future<void> set(
    String boxName,
    String key,
    dynamic data, {
    Duration? ttl,
  }) async {
    try {
      final box = _getBox(boxName);
      if (box == null) throw CacheException.boxNotOpen();

      final encoded = jsonEncode(data);
      await box.put('$key$_dataSuffix', encoded);

      if (ttl != null) {
        final expiry = DateTime.now().add(ttl).millisecondsSinceEpoch;
        await box.put('$key$_expirySuffix', expiry);
      } else {
        // Permanent — hapus expiry jika ada
        await box.delete('$key$_expirySuffix');
      }
    } on CacheException {
      rethrow;
    } catch (e) {
      throw CacheException.writeError();
    }
  }

  /// Ambil data dari cache — null jika tidak ada atau sudah expired
  Future<T?> get<T>(String boxName, String key) async {
    try {
      final box = _getBox(boxName);
      if (box == null) return null;

      // Cek expiry
      if (isExpired(boxName, key)) {
        await delete(boxName, key);
        return null;
      }

      final raw = box.get('$key$_dataSuffix');
      if (raw == null) return null;

      return jsonDecode(raw as String) as T;
    } catch (_) {
      return null;
    }
  }

  /// Cek apakah entry sudah expired
  bool isExpired(String boxName, String key) {
    try {
      final box = _getBox(boxName);
      if (box == null) return true;

      final expiryMs = box.get('$key$_expirySuffix') as int?;
      if (expiryMs == null) return false; // Permanent

      return DateTime.now().millisecondsSinceEpoch > expiryMs;
    } catch (_) {
      return true;
    }
  }

  /// Hapus satu entry
  Future<void> delete(String boxName, String key) async {
    final box = _getBox(boxName);
    if (box == null) return;
    await box.delete('$key$_dataSuffix');
    await box.delete('$key$_expirySuffix');
  }

  /// Clear seluruh box
  Future<void> clearBox(String boxName) async {
    final box = _getBox(boxName);
    await box?.clear();
  }

  /// Inisialisasi semua Hive boxes saat app startup
  static Future<void> initBoxes() async {
    await Future.wait([
      Hive.openBox(CacheKeys.boxWhoData),
      Hive.openBox(CacheKeys.boxKpspData),
      Hive.openBox(CacheKeys.boxChildrenCache),
      Hive.openBox(CacheKeys.boxGrowthCache),
      Hive.openBox(CacheKeys.boxSyncQueue),
      Hive.openBox(CacheKeys.boxUserProfile),
      Hive.openBox(CacheKeys.boxAdminDashboard),
    ]);
  }

  /// Reset singleton (untuk test isolation)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }
}
