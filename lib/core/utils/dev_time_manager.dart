import 'package:shared_preferences/shared_preferences.dart';

/// Developer Time Manager - untuk testing dengan waktu custom
///
/// Memungkinkan developer mengatur offset waktu untuk testing
/// fitur yang bergantung pada tanggal/waktu tanpa harus menunggu.
class DevTimeManager {
  DevTimeManager._();

  static DevTimeManager? _instance;
  static DevTimeManager get instance => _instance ??= DevTimeManager._();

  static const String _keyDevModeEnabled = 'dev_mode_enabled';
  static const String _keyTimeOffset = 'dev_time_offset_days';

  bool _devModeEnabled = false;
  int _timeOffsetDays = 0;
  SharedPreferences? _prefs;

  /// Initialize dari SharedPreferences
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _devModeEnabled = _prefs?.getBool(_keyDevModeEnabled) ?? false;
    _timeOffsetDays = _prefs?.getInt(_keyTimeOffset) ?? 0;
  }

  /// Apakah developer mode aktif
  bool get isDevModeEnabled => _devModeEnabled;

  /// Offset waktu dalam hari
  int get timeOffsetDays => _timeOffsetDays;

  /// Aktifkan/nonaktifkan developer mode
  Future<void> setDevMode(bool enabled) async {
    _devModeEnabled = enabled;
    await _prefs?.setBool(_keyDevModeEnabled, enabled);
    if (!enabled) {
      // Reset offset saat dev mode dimatikan
      await setTimeOffset(0);
    }
  }

  /// Set offset waktu (dalam hari)
  /// Positif = maju ke depan, Negatif = mundur ke belakang
  Future<void> setTimeOffset(int days) async {
    _timeOffsetDays = days;
    await _prefs?.setInt(_keyTimeOffset, days);
  }

  /// Dapatkan waktu sekarang dengan offset (jika dev mode aktif)
  DateTime get now {
    final realNow = DateTime.now();
    if (!_devModeEnabled || _timeOffsetDays == 0) {
      return realNow;
    }
    return realNow.add(Duration(days: _timeOffsetDays));
  }

  /// Dapatkan tanggal hari ini (tanpa jam) dengan offset
  DateTime get today {
    final n = now;
    return DateTime(n.year, n.month, n.day);
  }

  /// Reset ke waktu real
  Future<void> reset() async {
    await setTimeOffset(0);
  }

  /// Helper: tambah offset X hari
  Future<void> addDays(int days) async {
    await setTimeOffset(_timeOffsetDays + days);
  }

  /// Helper: kurangi offset X hari
  Future<void> subtractDays(int days) async {
    await setTimeOffset(_timeOffsetDays - days);
  }

  /// Helper: set ke tanggal spesifik (relatif terhadap hari ini)
  Future<void> setToDate(DateTime targetDate) async {
    final realNow = DateTime.now();
    final diff = targetDate.difference(realNow).inDays;
    await setTimeOffset(diff);
  }

  /// Format info untuk display
  String get displayInfo {
    if (!_devModeEnabled) return 'Dev Mode: OFF';
    if (_timeOffsetDays == 0) return 'Dev Mode: ON (Real Time)';

    final sign = _timeOffsetDays > 0 ? '+' : '';
    return 'Dev Mode: ON ($sign$_timeOffsetDays hari)';
  }

  /// Dapatkan tanggal display
  String get displayDate {
    final n = now;
    return '${n.day}/${n.month}/${n.year}';
  }
}
