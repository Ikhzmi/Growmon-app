import 'dart:convert';
import 'package:flutter/services.dart';

/// Engine to manage and cache the MPASI JSON data.
///
/// This includes:
/// - assets/mpasi_gizi_kia2024.json (general MPASI recommendations & guidelines)
/// - assets/resep_mpasi.json (Kemenkes verified recipes per age group)
class MpasiDataEngine {
  MpasiDataEngine._();

  static MpasiDataEngine? _instance;
  static MpasiDataEngine get instance => _instance ??= MpasiDataEngine._();

  bool _initialized = false;
  Map<String, dynamic> _rawData = {};
  List<Map<String, dynamic>> _panduanMpasi = [];
  Map<String, dynamic> _resepData = {};

  bool get isInitialized => _initialized;
  Map<String, dynamic> get rawData => _rawData;
  List<Map<String, dynamic>> get panduanMpasi => _panduanMpasi;
  Map<String, dynamic> get resepData => _resepData;

  /// Loads and decodes both JSON files asynchronously
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      // 1. Load general MPASI guidelines
      final rawGizi = await rootBundle.loadString('assets/mpasi_gizi_kia2024.json');
      _rawData = jsonDecode(rawGizi) as Map<String, dynamic>;
      final list = _rawData['panduan_mpasi'] as List? ?? [];
      _panduanMpasi = list.cast<Map<String, dynamic>>();

      // 2. Load recipes
      try {
        final rawResep = await rootBundle.loadString('assets/resep_mpasi.json');
        _resepData = jsonDecode(rawResep) as Map<String, dynamic>;
      } catch (e) {
        _resepData = {};
      }

      _initialized = true;
    } catch (e) {
      // Ensure we fail gracefully and do not block loading screens permanently
      _rawData = {};
      _panduanMpasi = [];
      _resepData = {};
      _initialized = true;
    }
  }
}
