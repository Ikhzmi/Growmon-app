// test/core/cache/cache_service_test.dart
//
// Unit test HiveCacheService — TTL logic dengan Hive in-memory
//
// Jalankan: flutter test test/core/cache/cache_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:growmon_app/core/cache/hive_cache_service.dart';

const _testBox = 'test_cache_box';

void main() {
  setUpAll(() async {
    // Hive in-memory (path null = memory only di test)
    Hive.init('.');
    await Hive.openBox(_testBox);
  });

  setUp(() async {
    HiveCacheService.resetInstance();
    await Hive.box(_testBox).clear();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  // ─── set & get ────────────────────────────────────────────────────────────

  group('HiveCacheService — set & get', () {
    test('simpan dan baca string', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'k_str', 'hello');
      final result = await cache.get<String>(_testBox, 'k_str');
      expect(result, equals('hello'));
    });

    test('simpan dan baca map', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'k_map', {'name': 'Aisyah', 'age': 12});
      final result = await cache.get<Map<String, dynamic>>(_testBox, 'k_map');
      expect(result, isNotNull);
      expect(result!['name'], equals('Aisyah'));
    });

    test('simpan dan baca list', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'k_list', [1, 2, 3]);
      final result = await cache.get<List<dynamic>>(_testBox, 'k_list');
      expect(result, equals([1, 2, 3]));
    });

    test('kunci tidak ada → null', () async {
      final result = await HiveCacheService.instance.get<String>(
        _testBox,
        'missing',
      );
      expect(result, isNull);
    });

    test('box tidak ada → null', () async {
      final result = await HiveCacheService.instance.get<String>(
        'no_box',
        'key',
      );
      expect(result, isNull);
    });
  });

  // ─── TTL — isExpired ──────────────────────────────────────────────────────

  group('HiveCacheService — isExpired', () {
    test('tanpa TTL → permanent, tidak expired', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'perm', 'data');
      expect(cache.isExpired(_testBox, 'perm'), isFalse);
    });

    test('dengan TTL 1 jam → belum expired segera setelah simpan', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'fresh', 'data', ttl: const Duration(hours: 1));
      expect(cache.isExpired(_testBox, 'fresh'), isFalse);
    });

    test('entry dengan expiry di masa lalu → expired', () async {
      final cache = HiveCacheService.instance;
      final box = Hive.box(_testBox);
      const key = 'stale';
      await box.put('${key}_data', '"stale value"');
      await box.put(
        '${key}_expiry',
        DateTime.now()
            .subtract(const Duration(seconds: 10))
            .millisecondsSinceEpoch,
      );
      expect(cache.isExpired(_testBox, key), isTrue);
    });
  });

  // ─── get expired entry ─────────────────────────────────────────────────────

  group('HiveCacheService — get expired entry', () {
    test('get kunci expired → null + otomatis dihapus', () async {
      final cache = HiveCacheService.instance;
      final box = Hive.box(_testBox);
      const key = 'old_key';
      await box.put('${key}_data', '"old data"');
      await box.put(
        '${key}_expiry',
        DateTime.now()
            .subtract(const Duration(minutes: 5))
            .millisecondsSinceEpoch,
      );

      final result = await cache.get<String>(_testBox, key);
      expect(result, isNull);
      // Setelah expired: data harus sudah dihapus
      expect(box.get('${key}_data'), isNull);
    });
  });

  // ─── delete ───────────────────────────────────────────────────────────────

  group('HiveCacheService — delete', () {
    test('hapus entry yang ada → null setelahnya', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'del', 'value');
      await cache.delete(_testBox, 'del');
      expect(await cache.get<String>(_testBox, 'del'), isNull);
    });

    test('hapus entry tidak ada → tidak error', () async {
      expect(
        () => HiveCacheService.instance.delete(_testBox, 'ghost'),
        returnsNormally,
      );
    });
  });

  // ─── clearBox ─────────────────────────────────────────────────────────────

  group('HiveCacheService — clearBox', () {
    test('clearBox menghapus semua entry', () async {
      final cache = HiveCacheService.instance;
      await cache.set(_testBox, 'x', '1');
      await cache.set(_testBox, 'y', '2');
      await cache.clearBox(_testBox);
      expect(await cache.get<String>(_testBox, 'x'), isNull);
      expect(await cache.get<String>(_testBox, 'y'), isNull);
    });
  });
}
