import 'dart:convert';
import 'package:flutter/services.dart';

/// Satu entri rekomendasi gizi dari growmondata.json
class GrowmonNutritionEntry {
  final String kelompokUsia;
  final int usiaMin;
  final int usiaMax;
  final String label;
  final List<String> tips;
  final String? sumber;

  const GrowmonNutritionEntry({
    required this.kelompokUsia,
    required this.usiaMin,
    required this.usiaMax,
    required this.label,
    required this.tips,
    this.sumber,
  });
}

/// Satu entri rekomendasi stimulasi dari growmondata.json
class GrowmonStimulasiEntry {
  final String kelompokUsia;
  final int usiaMin;
  final int usiaMax;
  final String label;
  final List<String> stimulasi;
  final String? sumber;

  const GrowmonStimulasiEntry({
    required this.kelompokUsia,
    required this.usiaMin,
    required this.usiaMax,
    required this.label,
    required this.stimulasi,
    this.sumber,
  });
}

/// Panduan gizi berdasarkan status gizi (BB/U Z-Score)
class GrowmonStatusGiziGuide {
  final String statusKey;
  final String label;
  final String zScoreRef;
  final List<String> panduanMakan;
  final String stimulasiTambahan;
  final String? tindakLanjut;

  const GrowmonStatusGiziGuide({
    required this.statusKey,
    required this.label,
    required this.zScoreRef,
    required this.panduanMakan,
    required this.stimulasiTambahan,
    this.tindakLanjut,
  });
}

/// Engine untuk membaca data dari growmondata.json (Buku KIA 2024 + SDIDTK)
///
/// Data:
/// - rekomendasi_gizi: MPASI tips berdasarkan kelompok usia
/// - rekomendasi_stimulasi: stimulasi tumbuh kembang berdasarkan usia
/// - rekomendasi_gizi_berdasar_status: panduan nutrisi berdasarkan status gizi Z-Score
class GrowmonDataEngine {
  GrowmonDataEngine._();

  static GrowmonDataEngine? _instance;
  static GrowmonDataEngine get instance => _instance ??= GrowmonDataEngine._();

  bool _initialized = false;

  final List<GrowmonNutritionEntry> _giziEntries = [];
  final List<GrowmonStimulasiEntry> _stimulasiEntries = [];
  final Map<String, GrowmonStatusGiziGuide> _statusGuides = {};

  Map<String, List<String>> _kpspIntervensi = {};

  Map<String, dynamic> _rawData = {};

  Map<String, List<Map<String, String>>>? _kategoriStatusGizi;

  /// Get all status labels for a specific indicator type
  /// Returns list of maps with 'label' and 'zscore' keys
  List<Map<String, String>> getKategoriStatusGizi(String indicatorType) {
    if (_kategoriStatusGizi != null &&
        _kategoriStatusGizi!.containsKey(indicatorType)) {
      return _kategoriStatusGizi![indicatorType]!;
    }
    return [];
  }

  /// Get the full name/description for an indicator type
  String getKategoriStatusGiziName(String indicatorType) {
    final data = _rawData['kategori_status_gizi'] as Map<String, dynamic>?;
    if (data == null) return '';
    final item = data[indicatorType] as Map<String, dynamic>?;
    return item?['nama'] as String? ?? '';
  }

  /// Get status label from Z-Score for BB_per_U (Weight for Age)
  String getStatusBBU(double zScore) {
    if (zScore < -3) return 'Berat badan sangat kurang (severely underweight)';
    if (zScore < -2) return 'Berat badan kurang (underweight)';
    if (zScore <= 1) return 'Berat badan normal';
    return 'Risiko berat badan lebih';
  }

  /// Get status label from Z-Score for PB_per_U atau TB_per_U (Height for Age)
  String getStatusTBU(double zScore) {
    if (zScore < -3) return 'Sangat pendek (severely stunted)';
    if (zScore < -2) return 'Pendek (stunted)';
    if (zScore <= 3) return 'Normal';
    return 'Tinggi';
  }

  /// Get status label from Z-Score for BB_per_PB atau BB_per_TB (Weight for Height)
  String getStatusBBTB(double zScore) {
    if (zScore < -3) return 'Gizi buruk (severely wasted)';
    if (zScore < -2) return 'Gizi kurang (wasted)';
    if (zScore <= 1) return 'Gizi baik (normal)';
    if (zScore <= 2) return 'Berisiko gizi lebih (possible risk of overweight)';
    if (zScore <= 3) return 'Gizi lebih (overweight)';
    return 'Obesitas (obese)';
  }

  /// Get status label from Z-Score for IMT_per_U (BMI for Age)
  String getStatusIMTU(double zScore) {
    if (zScore < -3) return 'Gizi buruk (severely wasted)';
    if (zScore < -2) return 'Gizi kurang (wasted)';
    if (zScore <= 1) return 'Gizi baik (normal)';
    if (zScore <= 2) return 'Berisiko gizi lebih (possible risk of overweight)';
    if (zScore <= 3) return 'Gizi lebih (overweight)';
    return 'Obesitas (obese)';
  }

  /// Load growmondata.json dari assets
  Future<void> initialize() async {
    if (_initialized) return;
    final raw = await rootBundle.loadString('assets/growmondata.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _parse(json);
    _initialized = true;

    try {
      final whoRaw = await rootBundle.loadString('assets/data.json');
      _rawData = jsonDecode(whoRaw) as Map<String, dynamic>;
      _parseKategoriStatusGizi();
    } catch (e) {}
  }

  void _parseKategoriStatusGizi() {
    final data = _rawData['kategori_status_gizi'] as Map<String, dynamic>?;
    if (data == null) return;

    _kategoriStatusGizi = {};
    data.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        final kategori = value['kategori'] as List?;
        if (kategori != null) {
          _kategoriStatusGizi![key] =
              kategori.map((item) {
                if (item is Map<String, dynamic>) {
                  return {
                    'label': item['label'] as String? ?? '',
                    'zscore': item['zscore'] as String? ?? '',
                  };
                }
                return <String, String>{};
              }).toList();
        }
      }
    });
  }

  void _parse(Map<String, dynamic> json) {
    final giziList = json['rekomendasi_gizi'] as List? ?? [];
    for (final item in giziList) {
      final m = item as Map<String, dynamic>;
      final tips = <String>[];

      final catatan = m['catatan_khusus'];
      if (catatan is List) tips.addAll(catatan.cast<String>());

      final prinsip = m['prinsip_mpasi'];
      if (prinsip is List) tips.addAll(prinsip.cast<String>());

      final hindari = m['makanan_dihindari'];
      if (hindari is List && hindari.isNotEmpty) {
        tips.add(
          'Hindari: ${(hindari as List<dynamic>).cast<String>().join(', ')}.',
        );
      }

      final menu = m['contoh_menu'];
      if (menu is List && menu.isNotEmpty) {
        tips.add(
          'Contoh menu: ${(menu as List<dynamic>).cast<String>().take(3).join('; ')}.',
        );
      }

      final takaran = m['takaran_mpasi_per_sekali_makan'];
      final frekuensi = m['frekuensi_mpasi'];
      if (takaran != null) tips.add('Takaran per sajian: $takaran.');
      if (frekuensi != null) tips.add('Frekuensi makan: $frekuensi.');

      _giziEntries.add(
        GrowmonNutritionEntry(
          kelompokUsia: m['kelompok_usia'] as String? ?? '',
          usiaMin: (m['usia_bulan_min'] as num?)?.toInt() ?? 0,
          usiaMax: (m['usia_bulan_max'] as num?)?.toInt() ?? 0,
          label: m['label'] as String? ?? '',
          tips:
              tips.isEmpty
                  ? ['Berikan makanan bergizi sesuai usia anak.']
                  : tips,
          sumber: m['sumber'] as String?,
        ),
      );
    }

    final stimList = json['rekomendasi_stimulasi'] as List? ?? [];
    for (final item in stimList) {
      final m = item as Map<String, dynamic>;
      final stimulasi = <String>[];

      final stim = m['stimulasi'];
      if (stim is List) stimulasi.addAll(stim.cast<String>());

      for (final key in m.keys) {
        if (key.startsWith('milestones_kpsp') && m[key] is List) {
          final ms = (m[key] as List).cast<String>();
          if (ms.isNotEmpty) {
            stimulasi.add('Milestone: ${ms.take(3).join('; ')}.');
          }
          break;
        }
      }

      _stimulasiEntries.add(
        GrowmonStimulasiEntry(
          kelompokUsia: m['kelompok_usia'] as String? ?? '',
          usiaMin: (m['usia_bulan_min'] as num?)?.toInt() ?? 0,
          usiaMax: (m['usia_bulan_max'] as num?)?.toInt() ?? 0,
          label: m['label'] as String? ?? '',
          stimulasi:
              stimulasi.isEmpty
                  ? ['Stimulasi anak sesuai usianya.']
                  : stimulasi,
          sumber: m['sumber'] as String?,
        ),
      );
    }

    final statusMap =
        json['rekomendasi_gizi_berdasar_status'] as Map<String, dynamic>? ?? {};
    statusMap.forEach((key, val) {
      final m = val as Map<String, dynamic>;
      final panduan = m['panduan_makan'];
      final panduanList =
          panduan is List
              ? panduan.cast<String>()
              : panduan is String
              ? [panduan]
              : <String>[];

      _statusGuides[key] = GrowmonStatusGiziGuide(
        statusKey: key,
        label: m['label'] as String? ?? '',
        zScoreRef: m['z_score'] as String? ?? '',
        panduanMakan: panduanList,
        stimulasiTambahan: m['stimulasi_tambahan'] as String? ?? '',
        tindakLanjut: m['tindak_lanjut'] as String?,
      );
    });

    final kpspMap = json['interpretasi_kpsp'] as Map<String, dynamic>? ?? {};
    kpspMap.forEach((key, val) {
      final m = val as Map<String, dynamic>;
      final intervensi = m['intervensi'];
      if (intervensi is List) {
        _kpspIntervensi[key] = intervensi.cast<String>();
      }
    });
  }

  /// Dapatkan rekomendasi gizi untuk usia tertentu (bulan)
  GrowmonNutritionEntry? getNutritionForAge(int ageMonths) {
    if (!_initialized) return null;
    for (final entry in _giziEntries) {
      if (ageMonths >= entry.usiaMin && ageMonths <= entry.usiaMax) {
        return entry;
      }
    }
    return _giziEntries.isNotEmpty ? _giziEntries.last : null;
  }

  /// Dapatkan rekomendasi stimulasi untuk usia tertentu (bulan)
  GrowmonStimulasiEntry? getStimulasiForAge(int ageMonths) {
    if (!_initialized) return null;
    for (final entry in _stimulasiEntries) {
      if (ageMonths >= entry.usiaMin && ageMonths <= entry.usiaMax) {
        return entry;
      }
    }
    return _stimulasiEntries.isNotEmpty ? _stimulasiEntries.last : null;
  }

  /// Dapatkan panduan gizi berdasarkan status gizi (nutritionalStatus code)
  /// [statusCode] : 'good' | 'under' | 'severe' | 'over' | 'obese' | 'risk'
  GrowmonStatusGiziGuide? getStatusGuide(String statusCode) {
    if (!_initialized) return null;
    return switch (statusCode) {
      'good' => _statusGuides['gizi_baik'],
      'under' => _statusGuides['gizi_kurang'],
      'severe' => _statusGuides['gizi_buruk'],
      'over' || 'obese' || 'risk' => _statusGuides['risiko_gizi_lebih'],
      _ => _statusGuides['gizi_baik'],
    };
  }

  /// Dapatkan panduan gizi berdasarkan Z-Score BB/PB atau BB/TB (6 Kategori Kemenkes)
  GrowmonStatusGiziGuide? getStatusGuideFromZScore(double zScore) {
    if (!_initialized) return null;
    if (zScore < -3) {
      // 1. Gizi buruk (severely wasted)
      return _statusGuides['gizi_buruk'];
    } else if (zScore >= -3 && zScore < -2) {
      // 2. Gizi kurang (wasted)
      return _statusGuides['gizi_kurang'];
    } else if (zScore >= -2 && zScore <= 1) {
      // 3. Gizi baik (normal)
      return _statusGuides['gizi_baik'];
    } else if (zScore > 1 && zScore <= 2) {
      // 4. Berisiko gizi lebih (possible risk of overweight)
      return _statusGuides['risiko_gizi_lebih'];
    } else if (zScore > 2 && zScore <= 3) {
      // 5. Gizi lebih (overweight)
      return _statusGuides['risiko_gizi_lebih'];
    } else {
      // 6. Obesitas (obese)
      return _statusGuides['risiko_gizi_lebih'];
    }
  }

  /// Dapatkan tips KPSP intervensi berdasarkan interpretasi
  /// [key]: 'sesuai' | 'meragukan' | 'penyimpangan'
  List<String> getKpspIntervensi(String key) {
    if (!_initialized) return [];
    return _kpspIntervensi[key] ?? [];
  }

  bool get isInitialized => _initialized;

  /// Access to raw WHO data for chart reference lines
  Map<String, dynamic> get rawData => _rawData;
}
