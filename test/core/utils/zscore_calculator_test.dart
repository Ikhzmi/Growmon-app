// test/core/utils/zscore_calculator_test.dart
//
// Unit test ZScoreCalculator — validasi dengan data WHO (20+ test case)
// Menggunakan initForTesting() untuk bypass Hive/asset
//
// Jalankan: flutter test test/core/utils/zscore_calculator_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:growmon_app/core/utils/zscore_calculator.dart';

// Data WHO minimal untuk test (diambil dari data.json asli)
Map<String, dynamic> _buildTestJson() {
  return {
    'standar_antropometri': {
      'laki_laki': {
        'BB_per_U': {
          'data': [
            {
              'umur_bulan': 0,
              'minus3SD': 2.1,
              'minus2SD': 2.5,
              'minus1SD': 2.9,
              'median': 3.3,
              'plus1SD': 3.9,
              'plus2SD': 4.4,
              'plus3SD': 5.0,
            },
            {
              'umur_bulan': 6,
              'minus3SD': 5.7,
              'minus2SD': 6.4,
              'minus1SD': 7.1,
              'median': 7.9,
              'plus1SD': 8.8,
              'plus2SD': 9.8,
              'plus3SD': 10.9,
            },
            {
              'umur_bulan': 12,
              'minus3SD': 6.9,
              'minus2SD': 7.7,
              'minus1SD': 8.6,
              'median': 9.6,
              'plus1SD': 10.8,
              'plus2SD': 12.0,
              'plus3SD': 13.3,
            },
            {
              'umur_bulan': 18,
              'minus3SD': 7.8,
              'minus2SD': 8.8,
              'minus1SD': 9.8,
              'median': 10.9,
              'plus1SD': 12.2,
              'plus2SD': 13.7,
              'plus3SD': 15.3,
            },
            {
              'umur_bulan': 24,
              'minus3SD': 8.6,
              'minus2SD': 9.7,
              'minus1SD': 10.8,
              'median': 12.2,
              'plus1SD': 13.6,
              'plus2SD': 15.3,
              'plus3SD': 17.1,
            },
          ],
        },
        'PB_per_U': {
          'data': [
            {
              'umur_bulan': 0,
              'minus3SD': 44.2,
              'minus2SD': 46.1,
              'minus1SD': 48.0,
              'median': 49.9,
              'plus1SD': 51.8,
              'plus2SD': 53.7,
              'plus3SD': 55.6,
            },
            {
              'umur_bulan': 6,
              'minus3SD': 61.2,
              'minus2SD': 63.3,
              'minus1SD': 65.5,
              'median': 67.6,
              'plus1SD': 69.8,
              'plus2SD': 71.9,
              'plus3SD': 74.0,
            },
            {
              'umur_bulan': 12,
              'minus3SD': 68.6,
              'minus2SD': 71.0,
              'minus1SD': 73.4,
              'median': 75.7,
              'plus1SD': 78.1,
              'plus2SD': 80.5,
              'plus3SD': 82.9,
            },
            {
              'umur_bulan': 18,
              'minus3SD': 74.2,
              'minus2SD': 76.9,
              'minus1SD': 79.6,
              'median': 82.3,
              'plus1SD': 85.0,
              'plus2SD': 87.7,
              'plus3SD': 90.4,
            },
            {
              'umur_bulan': 24,
              'minus3SD': 78.7,
              'minus2SD': 81.7,
              'minus1SD': 84.8,
              'median': 87.8,
              'plus1SD': 90.9,
              'plus2SD': 93.9,
              'plus3SD': 97.0,
            },
          ],
        },
      },
      'perempuan': {
        'BB_per_U': {
          'data': [
            {
              'umur_bulan': 12,
              'minus3SD': 6.3,
              'minus2SD': 7.0,
              'minus1SD': 7.9,
              'median': 8.9,
              'plus1SD': 10.1,
              'plus2SD': 11.5,
              'plus3SD': 13.1,
            },
            {
              'umur_bulan': 24,
              'minus3SD': 8.1,
              'minus2SD': 9.0,
              'minus1SD': 10.2,
              'median': 11.5,
              'plus1SD': 13.0,
              'plus2SD': 14.8,
              'plus3SD': 17.0,
            },
          ],
        },
        'PB_per_U': {
          'data': [
            {
              'umur_bulan': 12,
              'minus3SD': 66.3,
              'minus2SD': 68.9,
              'minus1SD': 71.4,
              'median': 74.0,
              'plus1SD': 76.6,
              'plus2SD': 79.2,
              'plus3SD': 81.7,
            },
            {
              'umur_bulan': 24,
              'minus3SD': 76.7,
              'minus2SD': 80.0,
              'minus1SD': 83.2,
              'median': 86.4,
              'plus1SD': 89.6,
              'plus2SD': 92.9,
              'plus3SD': 96.1,
            },
          ],
        },
      },
    },
  };
}

ZScoreCalculator _makeCalculator() {
  ZScoreCalculator.resetInstance();
  final calc = ZScoreCalculator.instance;
  calc.initForTesting(_buildTestJson());
  return calc;
}

void main() {
  late ZScoreCalculator calculator;

  setUp(() => calculator = _makeCalculator());

  // ─── BB/U Laki-laki 12 bulan ─────────────────────────────────────────────
  // median=9.6, plus1SD=10.8, minus1SD=8.6 → SD_atas=1.2, SD_bawah=1.0

  group('calculateZScore — BB/U Laki-laki 12 bulan', () {
    test('nilai = median (9.6) → zscore ≈ 0.0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 9.6,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('nilai = plus1SD (10.8) → zscore ≈ +1.0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 10.8,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(1.0, 0.01));
    });

    test('nilai = minus1SD (8.6) → zscore ≈ -1.0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 8.6,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(-1.0, 0.01));
    });

    test('nilai = minus2SD (7.7) → zscore < -1', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 7.7,
      );
      expect(z, isNotNull);
      expect(z!, lessThan(-1.0));
    });

    test('nilai = 5.0 (jauh di bawah -3SD) → zscore < -3', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 5.0,
      );
      expect(z, isNotNull);
      expect(z!, lessThan(-3.0));
    });

    test('nilai = 14.0 (di atas plus2SD) → zscore > +2', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 12,
        value: 14.0,
      );
      expect(z, isNotNull);
      expect(z!, greaterThan(2.0));
    });
  });

  // ─── BB/U Perempuan ───────────────────────────────────────────────────────
  // 12 bulan P: median=8.9, plus1SD=10.1, minus1SD=7.9

  group('calculateZScore — BB/U Perempuan 12 bulan', () {
    test('nilai = median (8.9) → zscore ≈ 0.0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'P',
        ageMonths: 12,
        value: 8.9,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('nilai = plus1SD (10.1) → zscore ≈ +1.0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'P',
        ageMonths: 12,
        value: 10.1,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(1.0, 0.01));
    });
  });

  // ─── PB/U Laki-laki ───────────────────────────────────────────────────────

  group('calculateZScore — PB/U Laki-laki 6 bulan', () {
    // 6 bulan L: median=67.6, plus1SD=69.8, minus2SD=63.3
    test('nilai = median (67.6) → zscore ≈ 0.0', () {
      final z = calculator.calculateZScore(
        indicator: 'PB_per_U',
        gender: 'L',
        ageMonths: 6,
        value: 67.6,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('nilai = 60.0 (di bawah -2SD) → zscore < -2 (Stunted)', () {
      final z = calculator.calculateZScore(
        indicator: 'PB_per_U',
        gender: 'L',
        ageMonths: 6,
        value: 60.0,
      );
      expect(z, isNotNull);
      expect(z!, lessThan(-2.0));
    });

    test('nilai = 74.0 (= plus3SD) → zscore ≈ +3', () {
      final z = calculator.calculateZScore(
        indicator: 'PB_per_U',
        gender: 'L',
        ageMonths: 6,
        value: 74.0,
      );
      expect(z, isNotNull);
      expect(z!, greaterThan(2.0));
    });
  });

  // ─── Beberapa usia WHO (spot check) ──────────────────────────────────────

  group('calculateZScore — spot check multi-usia L', () {
    test('0 bulan L, BB = median 3.3 → zscore ≈ 0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 0,
        value: 3.3,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('18 bulan L, BB = median 10.9 → zscore ≈ 0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 18,
        value: 10.9,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('24 bulan L, BB = median 12.2 → zscore ≈ 0', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 24,
        value: 12.2,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });

    test('24 bulan P, TB = median 86.4 → zscore ≈ 0', () {
      final z = calculator.calculateZScore(
        indicator: 'PB_per_U',
        gender: 'P',
        ageMonths: 24,
        value: 86.4,
      );
      expect(z, isNotNull);
      expect(z!, closeTo(0.0, 0.01));
    });
  });

  // ─── Interpolasi ──────────────────────────────────────────────────────────

  group('calculateZScore — interpolasi usia tidak tepat', () {
    test('usia 9 bulan (antara 6-12) → tidak null', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 9,
        value: 8.9,
      );
      expect(z, isNotNull);
      expect(z!.abs(), lessThan(2.0));
    });

    test('usia 15 bulan (antara 12-18) → tidak null', () {
      final z = calculator.calculateZScore(
        indicator: 'BB_per_U',
        gender: 'L',
        ageMonths: 15,
        value: 10.25,
      );
      expect(z, isNotNull);
    });
  });

  // ─── interpretWeightForAge ────────────────────────────────────────────────

  group('interpretWeightForAge', () {
    test('z < -3 → severelyUnderweight', () {
      expect(
        calculator.interpretWeightForAge(-3.5).status,
        NutritionalStatus.severelyUnderweight,
      );
    });
    test('z = -2.5 → underweight', () {
      expect(
        calculator.interpretWeightForAge(-2.5).status,
        NutritionalStatus.underweight,
      );
    });
    test('z = 0 → normal', () {
      expect(
        calculator.interpretWeightForAge(0).status,
        NutritionalStatus.normal,
      );
    });
    test('z = +1.0 → normal (batas atas inklusif)', () {
      expect(
        calculator.interpretWeightForAge(1.0).status,
        NutritionalStatus.normal,
      );
    });
    test('z = +1.5 → overweightRisk', () {
      expect(
        calculator.interpretWeightForAge(1.5).status,
        NutritionalStatus.overweightRisk,
      );
    });
  });

  // ─── interpretHeightForAge ────────────────────────────────────────────────

  group('interpretHeightForAge', () {
    test('z < -3 → severelyStunted', () {
      expect(
        calculator.interpretHeightForAge(-3.5).status,
        NutritionalStatus.severelyStunted,
      );
    });
    test('z = -2.5 → stunted', () {
      expect(
        calculator.interpretHeightForAge(-2.5).status,
        NutritionalStatus.stunted,
      );
    });
    test('z = 0 → normal', () {
      expect(
        calculator.interpretHeightForAge(0).status,
        NutritionalStatus.normal,
      );
    });
    test('z > 3 → tallStature', () {
      expect(
        calculator.interpretHeightForAge(3.5).status,
        NutritionalStatus.tallStature,
      );
    });
  });

  // ─── interpretWeightForHeight ─────────────────────────────────────────────

  group('interpretWeightForHeight', () {
    test('z < -3 → severelyWasted (Gizi Buruk)', () {
      final r = calculator.interpretWeightForHeight(-3.5);
      expect(r.status, NutritionalStatus.severelyWasted);
      expect(r.statusLabel, equals('Gizi Buruk'));
    });
    test('z = -2.5 → wasted (Gizi Kurang)', () {
      expect(
        calculator.interpretWeightForHeight(-2.5).status,
        NutritionalStatus.wasted,
      );
    });
    test('z = 0 → normal (Gizi Baik)', () {
      expect(
        calculator.interpretWeightForHeight(0).status,
        NutritionalStatus.normal,
      );
    });
    test('z = +1.5 → possibleOverweight', () {
      expect(
        calculator.interpretWeightForHeight(1.5).status,
        NutritionalStatus.possibleOverweight,
      );
    });
    test('z = +2.5 → overweight', () {
      expect(
        calculator.interpretWeightForHeight(2.5).status,
        NutritionalStatus.overweight,
      );
    });
    test('z = +3.5 → obese', () {
      expect(
        calculator.interpretWeightForHeight(3.5).status,
        NutritionalStatus.obese,
      );
    });
  });

  // ─── getNormalRange ───────────────────────────────────────────────────────

  group('getNormalRange', () {
    test('12 bulan L → rentang BB dan TB valid', () {
      final range = calculator.getNormalRange(12, 'L');
      expect(range, isNotNull);
      expect(range!.minWeight, closeTo(7.7, 0.01)); // minus2SD BB/U
      expect(range.maxWeight, closeTo(10.8, 0.01)); // plus1SD BB/U
      expect(range.minHeight, closeTo(71.0, 0.01)); // minus2SD PB/U
      expect(range.maxHeight, closeTo(82.9, 0.01)); // plus3SD PB/U
    });

    test('12 bulan P → rentang berbeda dari L', () {
      final range = calculator.getNormalRange(12, 'P');
      expect(range, isNotNull);
      expect(range!.minWeight, closeTo(7.0, 0.01)); // minus2SD BB/U P
    });

    test('usia tidak ada di tabel (7 bln) → null', () {
      expect(calculator.getNormalRange(7, 'L'), isNull);
    });
  });

  // ─── Edge cases ───────────────────────────────────────────────────────────

  group('Edge cases', () {
    test('belum init → calculateZScore return null', () {
      ZScoreCalculator.resetInstance();
      final raw = ZScoreCalculator.instance; // tidak di-init
      expect(
        raw.calculateZScore(
          indicator: 'BB_per_U',
          gender: 'L',
          ageMonths: 12,
          value: 9.6,
        ),
        isNull,
      );
    });

    test('gender tidak valid → null', () {
      expect(
        calculator.calculateZScore(
          indicator: 'BB_per_U',
          gender: 'X',
          ageMonths: 12,
          value: 9.6,
        ),
        isNull,
      );
    });

    test('indikator tidak valid → null', () {
      expect(
        calculator.calculateZScore(
          indicator: 'INVALID',
          gender: 'L',
          ageMonths: 12,
          value: 9.6,
        ),
        isNull,
      );
    });
  });
}
