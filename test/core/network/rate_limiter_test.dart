// test/core/network/rate_limiter_test.dart
//
// Unit test RateLimiter — pure Dart, tidak butuh Flutter/Firebase
//
// Jalankan: flutter test test/core/network/rate_limiter_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:growmon_app/core/network/rate_limiter.dart';

void main() {
  late RateLimiter limiter;

  setUp(() {
    limiter = RateLimiter();
  });

  // ─── allow() ──────────────────────────────────────────────────────────────

  group('RateLimiter.allow', () {
    test('request pertama selalu diizinkan', () {
      expect(limiter.allow('op_1'), isTrue);
    });

    test('10 request berturut-turut diizinkan', () {
      for (var i = 0; i < 10; i++) {
        expect(limiter.allow('op_2'), isTrue, reason: 'Request ke-${i + 1}');
      }
    });

    test('request ke-11 ditolak (melampaui batas 10/menit)', () {
      for (var i = 0; i < 10; i++) {
        limiter.allow('op_3');
      }
      expect(limiter.allow('op_3'), isFalse);
    });

    test('operasi berbeda tidak saling mempengaruhi', () {
      // Isi operasi A sampai penuh
      for (var i = 0; i < 10; i++) {
        limiter.allow('op_A');
      }
      // Operasi B masih bisa jalan
      expect(limiter.allow('op_B'), isTrue);
    });

    test('kunci kosong tidak menyebabkan error', () {
      expect(() => limiter.allow(''), returnsNormally);
    });
  });

  // ─── timeUntilNextAllowed() ────────────────────────────────────────────────

  group('RateLimiter.timeUntilNextAllowed', () {
    test('sebelum ada request apapun → Duration.zero', () {
      expect(limiter.timeUntilNextAllowed('clean'), equals(Duration.zero));
    });

    test('setelah 5 request (belum limit) → Duration.zero', () {
      for (var i = 0; i < 5; i++) {
        limiter.allow('op_partial');
      }
      expect(limiter.timeUntilNextAllowed('op_partial'), equals(Duration.zero));
    });

    test('setelah 10 request (sudah limit) → duration > 0', () {
      for (var i = 0; i < 10; i++) {
        limiter.allow('op_full');
      }
      final wait = limiter.timeUntilNextAllowed('op_full');
      expect(wait.inSeconds, greaterThan(0));
      expect(wait.inSeconds, lessThanOrEqualTo(60));
    });

    test('kunci yang belum pernah dipakai → Duration.zero', () {
      expect(limiter.timeUntilNextAllowed('never_used'), equals(Duration.zero));
    });
  });

  // ─── reset() ──────────────────────────────────────────────────────────────

  group('RateLimiter.reset', () {
    test('reset operasi → izinkan kembali setelah penuh', () {
      for (var i = 0; i < 10; i++) {
        limiter.allow('op_reset');
      }
      expect(limiter.allow('op_reset'), isFalse); // Sudah penuh

      limiter.reset('op_reset');
      expect(limiter.allow('op_reset'), isTrue); // Setelah reset → boleh lagi
    });

    test('reset operasi yang tidak ada → tidak error', () {
      expect(() => limiter.reset('non_existent'), returnsNormally);
    });

    test('reset hanya mempengaruhi operasi yang ditarget', () {
      for (var i = 0; i < 10; i++) {
        limiter.allow('op_A');
        limiter.allow('op_B');
      }
      limiter.reset('op_A');

      expect(limiter.allow('op_A'), isTrue); // A direset → boleh
      expect(limiter.allow('op_B'), isFalse); // B tidak direset → masih penuh
    });
  });

  // ─── resetAll() ───────────────────────────────────────────────────────────

  group('RateLimiter.resetAll', () {
    test('resetAll → semua operasi clear', () {
      for (var i = 0; i < 10; i++) {
        limiter.allow('alpha');
        limiter.allow('beta');
        limiter.allow('gamma');
      }

      limiter.resetAll();

      expect(limiter.allow('alpha'), isTrue);
      expect(limiter.allow('beta'), isTrue);
      expect(limiter.allow('gamma'), isTrue);
    });
  });

  // ─── RateLimitKeys constants ──────────────────────────────────────────────

  group('RateLimitKeys', () {
    test('semua key tersedia dan tidak kosong', () {
      expect(RateLimitKeys.saveGrowthRecord, isNotEmpty);
      expect(RateLimitKeys.saveKpspResult, isNotEmpty);
      expect(RateLimitKeys.updateUserProfile, isNotEmpty);
      expect(RateLimitKeys.saveChildData, isNotEmpty);
      expect(RateLimitKeys.queryAdminData, isNotEmpty);
    });

    test('semua key unik', () {
      final keys = [
        RateLimitKeys.saveGrowthRecord,
        RateLimitKeys.saveKpspResult,
        RateLimitKeys.updateUserProfile,
        RateLimitKeys.saveChildData,
        RateLimitKeys.queryAdminData,
      ];
      expect(keys.toSet().length, equals(keys.length));
    });
  });
}
