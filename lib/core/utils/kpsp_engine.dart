import 'dart:convert';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import '../cache/cache_keys.dart';
import '../cache/hive_cache_service.dart';
import '../constants/app_constants.dart';

/// Model satu pertanyaan KPSP
class KpspQuestion {
  const KpspQuestion({
    required this.no,
    required this.question,
    required this.domain,
    this.imagePath,
  });

  final int no;
  final String question;
  final String domain;

  /// Path gambar aset untuk pertanyaan ini (null jika tidak ada gambar)
  final String? imagePath;

  factory KpspQuestion.fromMap(Map<String, dynamic> map, {int? ageGroup}) {
    final no = (map['no'] as num).toInt();
    return KpspQuestion(
      no: no,
      question: map['pemeriksaan'] as String,
      domain: map['domain'] as String,
      imagePath: KpspEngine.getImagePath(ageGroup ?? 0, no),
    );
  }
}

/// Tindakan yang direkomendasikan berdasarkan hasil KPSP
class KpspIntervensi {
  const KpspIntervensi({
    required this.sesuai,
    required this.meragukan,
    required this.penyimpangan,
  });

  final List<String> sesuai;
  final List<String> meragukan;
  final List<String> penyimpangan;
}

/// Engine KPSP — load pertanyaan dari data.json, cache ke Hive
/// Pola sama dengan ZScoreCalculator (singleton, lazy-init)
class KpspEngine {
  KpspEngine._();

  static KpspEngine? _instance;
  static KpspEngine get instance => _instance ??= KpspEngine._();

  /// Daftar usia kelompok KPSP yang tersedia (urut)
  static const List<int> kpspAgeGroups = [6, 9, 12, 15, 18, 21, 24];

  /// Map usia → list pertanyaan (in-memory setelah init)
  final Map<int, List<KpspQuestion>> _questions = {};
  KpspIntervensi? _intervensi;
  bool _initialized = false;

  /// Inisialisasi: load data.json → cache ke Hive → baca ke memory
  Future<void> initialize() async {
    if (_initialized) return;

    final cache = HiveCacheService.instance;

    // Coba ambil dari Hive dulu
    final cachedRaw = await cache.get<Map<String, dynamic>>(
      CacheKeys.boxKpspData,
      CacheKeys.kpspDataKey,
    );

    Map<String, dynamic> json;
    if (cachedRaw != null) {
      json = cachedRaw;
    } else {
      // Load dari asset
      final raw = await rootBundle.loadString(AppConstants.assetDataJson);
      json = jsonDecode(raw) as Map<String, dynamic>;

      // Simpan ke Hive permanen
      await cache.set(
        CacheKeys.boxKpspData,
        CacheKeys.kpspDataKey,
        json,
        // Permanent (no TTL)
      );
    }

    _loadFromJson(json);
    _initialized = true;
  }

  void _loadFromJson(Map<String, dynamic> json) {
    // Parse pertanyaan KPSP
    final kpspList = (json['kpsp'] as List).cast<Map<String, dynamic>>();
    for (final group in kpspList) {
      final usia = (group['usia_bulan'] as num).toInt();
      final pertanyaanList =
          (group['pertanyaan'] as List).cast<Map<String, dynamic>>();
      _questions[usia] = pertanyaanList
          .map((m) => KpspQuestion.fromMap(m, ageGroup: usia))
          .toList();
    }

    // Parse intervensi
    final intervensiData =
        json['intervensi_kpsp'] as Map<String, dynamic>? ?? {};
    final tindakan = intervensiData['tindakan'] as Map<String, dynamic>? ?? {};

    _intervensi = KpspIntervensi(
      sesuai: _toStringList(tindakan['SESUAI']),
      meragukan: _toStringList(tindakan['MERAGUKAN']),
      penyimpangan: _toStringList(tindakan['PENYIMPANGAN']),
    );
  }

  List<String> _toStringList(dynamic value) {
    if (value == null) return [];
    return (value as List).cast<String>();
  }

  // ─── Public API ──────────────────────────────────────────────

  /// Kembalikan path asset gambar untuk soal KPSP.
  /// Hanya usia 6 dan 9 bulan yang saat ini memiliki gambar.
  /// Format: assets/images/kpsp/kpsp_{usia}_{no}.png
  /// Mengembalikan null jika gambar tidak tersedia untuk usia tsb.
  static String? getImagePath(int ageGroup, int questionNo) {
    // Daftar usia yang sudah ada gambarnya
    const agesWithImages = {6, 9, 12, 15, 18, 21, 24};
    if (!agesWithImages.contains(ageGroup)) return null;
    return 'assets/images/kpsp/kpsp_${ageGroup}_$questionNo.png';
  }

  /// Ambil pertanyaan KPSP untuk usia tertentu.
  /// Jika usia tidak tepat cocok, ambil kelompok usia terdekat ke bawah.
  /// Contoh: 13 bulan → kelompok 12 bulan
  List<KpspQuestion> getQuestions(int ageMonths) {
    if (!_initialized) return [];

    // Exact match dulu
    if (_questions.containsKey(ageMonths)) {
      return _questions[ageMonths]!;
    }

    // Cari kelompok terdekat ke bawah
    int? bestGroup;
    for (final group in kpspAgeGroups) {
      if (group <= ageMonths) {
        bestGroup = group;
      }
    }

    if (bestGroup == null) {
      // Usia kurang dari 6 bulan — gunakan kelompok 6 bulan
      return _questions[kpspAgeGroups.first] ?? [];
    }

    return _questions[bestGroup] ?? [];
  }

  /// Dapatkan kelompok usia KPSP yang berlaku untuk usia tertentu
  int getEffectiveAgeGroup(int ageMonths) {
    int? bestGroup;
    for (final group in kpspAgeGroups) {
      if (group <= ageMonths) bestGroup = group;
    }
    return bestGroup ?? kpspAgeGroups.first;
  }

  /// Hitung skor dari map jawaban {'q1': true, 'q2': false, ...}
  int calculateScore(Map<String, bool> answers) {
    return answers.values.where((v) => v).length;
  }

  /// Dapatkan tindakan intervensi berdasarkan interpretasi
  List<String> getIntervensiActions(String interpretationCode) {
    if (_intervensi == null) return [];
    return switch (interpretationCode.toLowerCase()) {
      'appropriate' => _intervensi!.sesuai,
      'doubtful' => _intervensi!.meragukan,
      'deviation' => _intervensi!.penyimpangan,
      _ => _intervensi!.penyimpangan,
    };
  }

  bool get isInitialized => _initialized;

  /// Init langsung dari JSON (untuk unit test, bypass Hive/asset)
  @visibleForTesting
  void initForTesting(Map<String, dynamic> json) {
    _loadFromJson(json);
    _initialized = true;
  }

  /// Reset ke state awal (untuk test isolation)
  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }
}
