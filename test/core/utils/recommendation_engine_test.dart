// test/core/utils/recommendation_engine_test.dart
//
// Unit test RecommendationEngine — stateless, tidak perlu Hive/Firebase
//
// Jalankan: flutter test test/core/utils/recommendation_engine_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:growmon_app/core/utils/recommendation_engine.dart';
import 'package:growmon_app/shared/models/kpsp_result_model.dart';

void main() {
  // ─── generate() → output tidak null / tidak kosong ──────────────────────

  group('RecommendationEngine.generate — output structure', () {
    test('menghasilkan RecommendationResult yang valid', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result, isNotNull);
      expect(result.ageMonths, equals(12));
      expect(result.nutritionTips, isNotEmpty);
      expect(result.stimulationTips, isNotEmpty);
      expect(result.summary, isNotEmpty);
      expect(result.urgencyLevel, isIn(['normal', 'warning', 'danger']));
    });

    test('semua kombinasi status gizi menghasilkan result', () {
      for (final status in ['good', 'under', 'severe', 'over', 'obese']) {
        final result = RecommendationEngine.generate(
          nutritionalStatus: status,
          kpspInterpretation: KpspInterpretation.appropriate,
          ageMonths: 12,
        );
        expect(
          result.nutritionTips,
          isNotEmpty,
          reason: 'Status $status harus punya tips',
        );
      }
    });

    test('semua kombinasi KPSP interpretasi menghasilkan result', () {
      for (final kpsp in KpspInterpretation.values) {
        final result = RecommendationEngine.generate(
          nutritionalStatus: 'good',
          kpspInterpretation: kpsp,
          ageMonths: 12,
        );
        expect(
          result.stimulationTips,
          isNotEmpty,
          reason: 'KPSP ${kpsp.name} harus punya stimulasi tips',
        );
      }
    });
  });

  // ─── urgencyLevel ────────────────────────────────────────────────────────

  group('RecommendationEngine.generate — urgencyLevel', () {
    test('gizi baik + KPSP sesuai → urgency normal', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('normal'));
    });

    test('gizi kurang + KPSP sesuai → urgency warning', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'under',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('warning'));
    });

    test('gizi baik + KPSP meragukan → urgency warning', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.doubtful,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('warning'));
    });

    test('gizi buruk + KPSP sesuai → urgency danger', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'severe',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('danger'));
    });

    test('gizi baik + KPSP penyimpangan → urgency danger', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.deviation,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('danger'));
    });

    test(
      'gizi buruk + KPSP penyimpangan → urgency danger (keduanya danger)',
      () {
        final result = RecommendationEngine.generate(
          nutritionalStatus: 'severe',
          kpspInterpretation: KpspInterpretation.deviation,
          ageMonths: 12,
        );
        expect(result.urgencyLevel, equals('danger'));
      },
    );
  });

  // ─── summary ─────────────────────────────────────────────────────────────

  group('RecommendationEngine.generate — summary content', () {
    test('gizi baik + KPSP sesuai → summary positif (teruskan)', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.summary.toLowerCase(), contains('teruskan'));
    });

    test('gizi buruk → summary mengandung perintah SEGERA', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'severe',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.summary.toUpperCase(), contains('SEGERA'));
    });

    test('KPSP penyimpangan → summary mengandung perintah SEGERA', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.deviation,
        ageMonths: 12,
      );
      expect(result.summary.toUpperCase(), contains('SEGERA'));
    });

    test('gizi kurang → summary mengandung kata perhatian', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'under',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.summary.toLowerCase(), contains('perlu perhatian'));
    });

    test('summary selalu mengandung info status gizi', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.summary, contains('Status gizi'));
    });
  });

  // ─── normalisasi status ───────────────────────────────────────────────────

  group('RecommendationEngine — normalisasi status gizi', () {
    test('"normal" dinormalisasi ke "good"', () {
      final r1 = RecommendationEngine.generate(
        nutritionalStatus: 'normal',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      final r2 = RecommendationEngine.generate(
        nutritionalStatus: 'good',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(r1.urgencyLevel, equals(r2.urgencyLevel));
    });

    test('"baik" dinormalisasi ke "good"', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'baik',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result.urgencyLevel, equals('normal'));
    });

    test('"buruk" dinormalisasi ke "severe"', () {
      final r1 = RecommendationEngine.generate(
        nutritionalStatus: 'buruk',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(r1.urgencyLevel, equals('danger'));
    });

    test('status tidak dikenal → fallback "good" (tidak crash)', () {
      final result = RecommendationEngine.generate(
        nutritionalStatus: 'xyz_unknown',
        kpspInterpretation: KpspInterpretation.appropriate,
        ageMonths: 12,
      );
      expect(result, isNotNull);
      expect(result.urgencyLevel, equals('normal')); // fallback ke good
    });
  });

  // ─── variasi usia ────────────────────────────────────────────────────────

  group('RecommendationEngine — variasi usia', () {
    for (final age in [6, 9, 12, 15, 18, 21, 24]) {
      test('usia $age bulan → tips tidak kosong', () {
        final result = RecommendationEngine.generate(
          nutritionalStatus: 'good',
          kpspInterpretation: KpspInterpretation.appropriate,
          ageMonths: age,
        );
        expect(result.nutritionTips, isNotEmpty);
        expect(result.stimulationTips, isNotEmpty);
      });
    }
  });
}
