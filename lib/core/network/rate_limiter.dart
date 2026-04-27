import '../constants/app_constants.dart';

/// Rate limiter berbasis timestamp lokal
/// Mencegah terlalu banyak request ke Firestore (max 10/menit per operasi)
/// Sesuai plan_devA.md — Sprint 4: Rate Limiter
class RateLimiter {
  RateLimiter();

  final Map<String, List<DateTime>> _requests = {};

  static const int _maxRequests = AppConstants.rateLimitMaxRequests;
  static const Duration _window = AppConstants.rateLimitWindow;

  /// Cek apakah operasi [key] diizinkan saat ini
  /// Returns `true` jika masih dalam batas, `false` jika sudah limit
  bool allow(String key) {
    final now = DateTime.now();
    _requests[key] ??= [];
    // Hapus request yang sudah lebih dari 1 menit
    _requests[key]!.removeWhere((t) => now.difference(t) > _window);

    if (_requests[key]!.length >= _maxRequests) {
      return false;
    }
    _requests[key]!.add(now);
    return true;
  }

  /// Durasi waktu sampai request berikutnya diizinkan
  Duration timeUntilNextAllowed(String key) {
    final now = DateTime.now();
    final requests = _requests[key] ?? [];
    if (requests.isEmpty || requests.length < _maxRequests) {
      return Duration.zero;
    }

    // Cari request paling lama yang masih dalam window
    requests.sort();
    final oldest = requests.first;
    final nextAllowedAt = oldest.add(_window);
    final remaining = nextAllowedAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Reset limit untuk operasi tertentu (misal: setelah logout)
  void reset(String key) {
    _requests.remove(key);
  }

  /// Reset semua limit
  void resetAll() {
    _requests.clear();
  }
}

/// Key constants untuk operasi yang perlu di-rate-limit
class RateLimitKeys {
  static const String saveGrowthRecord = 'save_growth';
  static const String saveKpspResult = 'save_kpsp';
  static const String updateUserProfile = 'update_profile';
  static const String saveChildData = 'save_child';
  static const String queryAdminData = 'query_admin';
}
