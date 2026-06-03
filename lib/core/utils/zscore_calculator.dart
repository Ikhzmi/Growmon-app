import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import '../cache/hive_cache_service.dart';
import '../cache/cache_keys.dart';
import '../constants/app_constants.dart';


/// Satu baris data standar antropometri WHO per usia
class WhoReferenceRow {
  const WhoReferenceRow({
    required this.ageMonths,
    required this.minus3SD,
    required this.minus2SD,
    required this.minus1SD,
    required this.median,
    required this.plus1SD,
    required this.plus2SD,
    required this.plus3SD,
  });

  final int ageMonths;
  final double minus3SD;
  final double minus2SD;
  final double minus1SD;
  final double median;
  final double plus1SD;
  final double plus2SD;
  final double plus3SD;

  factory WhoReferenceRow.fromMap(Map<String, dynamic> map) {
    return WhoReferenceRow(
      ageMonths: (map['umur_bulan'] as num).toInt(),
      minus3SD: (map['minus3SD'] as num).toDouble(),
      minus2SD: (map['minus2SD'] as num).toDouble(),
      minus1SD: (map['minus1SD'] as num).toDouble(),
      median: (map['median'] as num).toDouble(),
      plus1SD: (map['plus1SD'] as num).toDouble(),
      plus2SD: (map['plus2SD'] as num).toDouble(),
      plus3SD: (map['plus3SD'] as num).toDouble(),
    );
  }
}

/// Satu baris data standar BB/PB (Weight for Length) WHO per panjang/tinggi
class WflReferenceRow {
  const WflReferenceRow({
    required this.lengthCm,
    required this.minus3SD,
    required this.minus2SD,
    required this.minus1SD,
    required this.median,
    required this.plus1SD,
    required this.plus2SD,
    required this.plus3SD,
  });

  final double lengthCm;
  final double minus3SD;
  final double minus2SD;
  final double minus1SD;
  final double median;
  final double plus1SD;
  final double plus2SD;
  final double plus3SD;

  factory WflReferenceRow.fromMap(Map<String, dynamic> map) {
    return WflReferenceRow(
      lengthCm: (map['panjang_badan_cm'] as num).toDouble(),
      minus3SD: (map['minus3SD'] as num).toDouble(),
      minus2SD: (map['minus2SD'] as num).toDouble(),
      minus1SD: (map['minus1SD'] as num).toDouble(),
      median: (map['median'] as num).toDouble(),
      plus1SD: (map['plus1SD'] as num).toDouble(),
      plus2SD: (map['plus2SD'] as num).toDouble(),
      plus3SD: (map['plus3SD'] as num).toDouble(),
    );
  }
}

/// Hasil Z-Score dan interpretasinya
class ZScoreResult {
  const ZScoreResult({
    required this.zScore,
    required this.status,
    required this.statusLabel,
  });

  final double zScore;
  final NutritionalStatus status;
  final String statusLabel;
}

/// Rentang nilai normal per usia & jenis kelamin
class NormalRange {
  const NormalRange({
    required this.ageMonths,
    required this.gender,
    required this.minWeight,
    required this.maxWeight,
    required this.minHeight,
    required this.maxHeight,
  });

  final int ageMonths;
  final String gender;
  final double minWeight;
  final double maxWeight;
  final double minHeight;
  final double maxHeight;
}

/// Status gizi sesuai standar Kemenkes
enum NutritionalStatus {
  severelyUnderweight,
  underweight,
  normal,
  overweightRisk,
  overweight,
  obese,
  severelyStunted,
  stunted,
  tallStature,

  severelyWasted,
  wasted,
  possibleOverweight,
}


/// Engine Z-Score WHO untuk Growmon App
/// Memuat data dari assets/data.json → cache ke Hive → kalkulasi Z-Score
class ZScoreCalculator {
  ZScoreCalculator._();

  static ZScoreCalculator? _instance;
  static ZScoreCalculator get instance => _instance ??= ZScoreCalculator._();

  final Map<String, List<WhoReferenceRow>> _data = {};
  final Map<String, List<WflReferenceRow>> _wflData = {};
  bool _initialized = false;

  /// Inisialisasi: load data.json → cache ke Hive → baca ke memory
  Future<void> initialize() async {
    if (_initialized) return;

    final cache = HiveCacheService.instance;

    final cached = await cache.get<Map<String, dynamic>>(
      CacheKeys.boxWhoData,
      CacheKeys.whoDataKey,
    );

    if (cached != null) {
      _loadFromMap(cached);
    } else {
      final raw = await rootBundle.loadString(AppConstants.assetDataJson);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _loadFromMap(json);

      await cache.set(CacheKeys.boxWhoData, CacheKeys.whoDataKey, json);
    }

    await _loadWflData();

    _initialized = true;
  }

  /// Load BB/PB (Weight for Length) data dari dua file terpisah
  Future<void> _loadWflData() async {
    try {
      final lakiLakiRaw = await rootBundle.loadString('assets/bb_per_pb_laki_laki.json');
      final perempuanRaw = await rootBundle.loadString('assets/bb_per_pb_perempuan.json');

      final lakiJson = jsonDecode(lakiLakiRaw) as Map<String, dynamic>;
      final perempuanJson = jsonDecode(perempuanRaw) as Map<String, dynamic>;

      _parseAndStoreWfl(lakiJson['data'] as List, 'L');
      _parseAndStoreWfl(perempuanJson['data'] as List, 'P');
    } catch (e, stack) {
      print('❌ Error loading BB/PB data: $e');
      print(stack);
    }
  }

  void _parseAndStoreWfl(List dataList, String genderCode) {
    final key = 'BB_per_PB_$genderCode';
    _wflData[key] = dataList
        .cast<Map<String, dynamic>>()
        .map(WflReferenceRow.fromMap)
        .toList();
  }

  void _loadFromMap(Map<String, dynamic> json) {
    final standar = json['standar_antropometri'] as Map<String, dynamic>;

    _parseAndStore(standar, 'laki_laki', 'L');
    _parseAndStore(standar, 'perempuan', 'P');
  }

  void _parseAndStore(
    Map<String, dynamic> standar,
    String genderKey,
    String genderCode,
  ) {
    final genderData = standar[genderKey] as Map<String, dynamic>;

    for (final indicator in ['BB_per_U', 'PB_per_U']) {
      if (!genderData.containsKey(indicator)) continue;
      final dataList =
          (genderData[indicator]['data'] as List).cast<Map<String, dynamic>>();
      final key = _makeKey(indicator, genderCode);
      _data[key] = dataList.map(WhoReferenceRow.fromMap).toList();
    }
  }

  static String _makeKey(String indicator, String gender) =>
      '${indicator}_$gender';

  /// Dapatkan referensi WHO untuk indikator, gender, dan usia
  WhoReferenceRow? _getReference(
    String indicator,
    String gender,
    int ageMonths,
  ) {
    final rows = _data[_makeKey(indicator, gender)];
    if (rows == null) return null;
    try {
      return rows.firstWhere((r) => r.ageMonths == ageMonths);
    } catch (_) {
      return null;
    }
  }

  /// Hitung Z-Score menggunakan interpolasi linear jika perlu
  /// Rumus: zScore = (nilai - median) / SD
  double? calculateZScore({
    required String indicator,
    required String gender,
    required int ageMonths,
    required double value,
  }) {
    if (!_initialized) return null;
    final cleanGender = gender.trim().toLowerCase();
    final String normalizedGender;
    if (cleanGender.startsWith('l') || cleanGender == 'male') {
      normalizedGender = 'L';
    } else if (cleanGender.startsWith('p') || cleanGender == 'female') {
      normalizedGender = 'P';
    } else {
      return null;
    }
    WhoReferenceRow? ref = _getReference(indicator, normalizedGender, ageMonths);

    if (ref == null) {
      final rows = _data[_makeKey(indicator, normalizedGender)];
      if (rows == null) return null;

      WhoReferenceRow? lower;
      WhoReferenceRow? upper;

      for (final row in rows) {
        if (row.ageMonths <= ageMonths) lower = row;
        if (row.ageMonths >= ageMonths && upper == null) upper = row;
      }

      if (lower == null || upper == null) return null;
      if (lower.ageMonths == upper.ageMonths) {
        ref = lower;
      } else {
        final t =
            (ageMonths - lower.ageMonths) / (upper.ageMonths - lower.ageMonths);
        final interpolatedMedian =
            lower.median + t * (upper.median - lower.median);
        final interpolatedMinus1 =
            lower.minus1SD + t * (upper.minus1SD - lower.minus1SD);
        final interpolatedPlus1 =
            lower.plus1SD + t * (upper.plus1SD - lower.plus1SD);

        if (value >= interpolatedMedian) {
          final sd = interpolatedPlus1 - interpolatedMedian;
          if (sd <= 0) return null;
          return (value - interpolatedMedian) / sd;
        } else {
          final sd = interpolatedMedian - interpolatedMinus1;
          if (sd <= 0) return null;
          return (value - interpolatedMedian) / sd;
        }
      }
    }

    if (value >= ref.median) {
      final sd = ref.plus1SD - ref.median;
      if (sd <= 0) return null;
      return (value - ref.median) / sd;
    } else {
      final sd = ref.median - ref.minus1SD;
      if (sd <= 0) return null;
      return (value - ref.median) / sd;
    }
  }

  /// Hitung Z-Score BB/TB (Weight for Height/Length)
  /// Berdasarkan berat dan tinggi/panjang anak
  double? calculateZScoreWeightForHeight({
    required String gender,
    required double weightKg,
    required double heightCm,
  }) {
    if (!_initialized) return null;
    final cleanGender = gender.trim().toLowerCase();
    final String normalizedGender;
    if (cleanGender.startsWith('l') || cleanGender == 'male') {
      normalizedGender = 'L';
    } else if (cleanGender.startsWith('p') || cleanGender == 'female') {
      normalizedGender = 'P';
    } else {
      return null;
    }
    final rows = _wflData['BB_per_PB_$normalizedGender'];
    if (rows == null || rows.isEmpty) return null;

    WflReferenceRow? lower;
    WflReferenceRow? upper;

    for (final row in rows) {
      if (row.lengthCm <= heightCm) lower = row;
      if (row.lengthCm >= heightCm && upper == null) upper = row;
    }

    WflReferenceRow ref;
    if (lower == null) {
      ref = upper!;
    } else if (upper == null) {
      ref = lower;
    } else if (lower.lengthCm == upper.lengthCm) {
      ref = lower;
    } else {
      final t = (heightCm - lower.lengthCm) / (upper.lengthCm - lower.lengthCm);
      final interpolatedMedian = lower.median + t * (upper.median - lower.median);
      final interpolatedMinus1 = lower.minus1SD + t * (upper.minus1SD - lower.minus1SD);
      final interpolatedPlus1 = lower.plus1SD + t * (upper.plus1SD - lower.plus1SD);

      if (weightKg >= interpolatedMedian) {
        final sd = interpolatedPlus1 - interpolatedMedian;
        if (sd <= 0) return null;
        return (weightKg - interpolatedMedian) / sd;
      } else {
        final sd = interpolatedMedian - interpolatedMinus1;
        if (sd <= 0) return null;
        return (weightKg - interpolatedMedian) / sd;
      }
    }

    if (weightKg >= ref.median) {
      final sd = ref.plus1SD - ref.median;
      if (sd <= 0) return null;
      return (weightKg - ref.median) / sd;
    } else {
      final sd = ref.median - ref.minus1SD;
      if (sd <= 0) return null;
      return (weightKg - ref.median) / sd;
    }
  }


  /// Interpretasi BB/U (Berat Badan menurut Umur)
  /// Label sesuai data.json Kemenkes
  ZScoreResult interpretWeightForAge(double zScore) {
    if (zScore <= -3) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.severelyUnderweight,
        statusLabel: 'Berat badan sangat kurang (severely underweight)',
      );
    } else if (zScore < -2) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.underweight,
        statusLabel: 'Berat badan kurang (underweight)',
      );
    } else if (zScore <= 1) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.normal,
        statusLabel: 'Berat badan normal',
      );
    } else {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.overweightRisk,
        statusLabel: 'Risiko berat badan lebih',
      );
    }
  }

  /// Interpretasi PB/U atau TB/U (Tinggi/Panjang Badan menurut Umur)
  /// Label sesuai data.json Kemenkes
  ZScoreResult interpretHeightForAge(double zScore) {
    if (zScore <= -3) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.severelyStunted,
        statusLabel: 'Sangat pendek (severely stunted)',
      );
    } else if (zScore < -2) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.stunted,
        statusLabel: 'Pendek (stunted)',
      );
    } else if (zScore <= 3) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.normal,
        statusLabel: 'Normal',
      );
    } else {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.tallStature,
        statusLabel: 'Tinggi',
      );
    }
  }

  /// Interpretasi BB/TB (Berat Badan menurut Tinggi/Panjang Badan)
  /// Pembagian status berdasarkan Z-Score:
  /// < -3    → Gizi buruk (obese)
  /// >= -3 and < -2 → Gizi kurang (wasted)
  /// >= -2 and <= 1  → Gizi baik (normal)
  /// > 1 and <= 2   → Berisiko (possibleOverweight)
  /// > 2 and <= 3   → Gizi lebih (overweight)
  /// > 3            → Obesitas (obese)
  ZScoreResult interpretWeightForHeight(double zScore) {
    if (zScore < -3) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.severelyWasted,
        statusLabel: 'Gizi Buruk',
      );
    } else if (zScore >= -3 && zScore < -2) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.wasted,
        statusLabel: 'Gizi Kurang',
      );
    } else if (zScore >= -2 && zScore <= 1) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.normal,
        statusLabel: 'Gizi Baik',
      );
    } else if (zScore > 1 && zScore <= 2) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.possibleOverweight,
        statusLabel: 'Berisiko Gizi Lebih',
      );
    } else if (zScore > 2 && zScore <= 3) {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.overweight,
        statusLabel: 'Gizi Lebih',
      );
    } else {
      return ZScoreResult(
        zScore: zScore,
        status: NutritionalStatus.obese,
        statusLabel: 'Obesitas',
      );
    }
  }

  /// Dapatkan rentang nilai normal BB & TB untuk usia & gender tertentu
  NormalRange? getNormalRange(int ageMonths, String gender) {
    final bbRef = _getReference('BB_per_U', gender, ageMonths);
    final pbRef = _getReference('PB_per_U', gender, ageMonths);
    if (bbRef == null || pbRef == null) return null;

    return NormalRange(
      ageMonths: ageMonths,
      gender: gender,
      minWeight: bbRef.minus2SD,
      maxWeight: bbRef.plus1SD,
      minHeight: pbRef.minus2SD,
      maxHeight: pbRef.plus3SD,
    );
  }

  /// Dapatkan nilai referensi BB/PB (WFL) untuk tinggi tertentu, gender, dan SD key
  /// [sdKey]: 'minus3SD' | 'minus2SD' | 'median' | 'plus2SD' | 'plus3SD'
  /// [gender]: 'L' atau 'P'
  double? getWflReferenceValue(double heightCm, String gender, String sdKey) {
    if (!_initialized) return null;
    final rows = _wflData['BB_per_PB_$gender'];
    if (rows == null || rows.isEmpty) return null;

    WflReferenceRow? lower;
    WflReferenceRow? upper;

    for (final row in rows) {
      if (row.lengthCm <= heightCm) lower = row;
      if (row.lengthCm >= heightCm && upper == null) upper = row;
    }

    WflReferenceRow ref;
    if (lower == null && upper == null) return null;
    if (lower == null) {
      ref = upper!;
    } else if (upper == null) {
      ref = lower;
    } else if (lower.lengthCm == upper.lengthCm) {
      ref = lower;
    } else {
      final t = (heightCm - lower.lengthCm) / (upper.lengthCm - lower.lengthCm);
      double interpolate(double a, double b) => a + t * (b - a);
      switch (sdKey) {
        case 'minus3SD': return interpolate(lower.minus3SD, upper.minus3SD);
        case 'minus2SD': return interpolate(lower.minus2SD, upper.minus2SD);
        case 'median':   return interpolate(lower.median, upper.median);
        case 'plus2SD':  return interpolate(lower.plus2SD, upper.plus2SD);
        case 'plus3SD':  return interpolate(lower.plus3SD, upper.plus3SD);
        default: return null;
      }
    }

    switch (sdKey) {
      case 'minus3SD': return ref.minus3SD;
      case 'minus2SD': return ref.minus2SD;
      case 'median':   return ref.median;
      case 'plus2SD':  return ref.plus2SD;
      case 'plus3SD':  return ref.plus3SD;
      default: return null;
    }
  }

  /// Init langsung dari JSON (untuk unit test, bypass Hive/asset)
  @visibleForTesting
  void initForTesting(Map<String, dynamic> json) {
    _loadFromMap(json);
    _initialized = true;
  }

  /// Reset ke state awal (untuk test isolation)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }
}
