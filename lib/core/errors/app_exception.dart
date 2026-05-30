/// Custom exception types untuk Growmon App
/// Setiap exception memiliki pesan yang user-friendly dalam Bahasa Indonesia
abstract class AppException implements Exception {
  const AppException(this.message, {this.code});
  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType($code): $message';
}

/// Exception terkait autentikasi Firebase
class AuthException extends AppException {
  const AuthException(super.message, {super.code});

  factory AuthException.invalidEmail() =>
      const AuthException('Format email tidak valid.', code: 'invalid-email');

  factory AuthException.wrongPassword() => const AuthException(
    'Password yang Anda masukkan salah.',
    code: 'wrong-password',
  );

  factory AuthException.userNotFound() => const AuthException(
    'Akun tidak ditemukan. Silakan mendaftar terlebih dahulu.',
    code: 'user-not-found',
  );

  factory AuthException.userDisabled() => const AuthException(
    'Akun Anda telah dinonaktifkan. Hubungi admin.',
    code: 'user-disabled',
  );

  factory AuthException.emailAlreadyInUse() => const AuthException(
    'Email sudah terdaftar. Silakan login atau gunakan email lain.',
    code: 'email-already-in-use',
  );

  factory AuthException.weakPassword() => const AuthException(
    'Password terlalu lemah. Gunakan minimal 8 karakter.',
    code: 'weak-password',
  );

  factory AuthException.tooManyRequests() => const AuthException(
    'Terlalu banyak percobaan. Silakan coba lagi beberapa saat.',
    code: 'too-many-requests',
  );

  factory AuthException.networkError() => const AuthException(
    'Koneksi bermasalah. Periksa koneksi internet Anda.',
    code: 'network-request-failed',
  );

  factory AuthException.phoneNotFound() => const AuthException(
    'Nomor HP tidak terdaftar. Pastikan Anda mendaftar dengan nomor ini.',
    code: 'phone-not-found',
  );

  factory AuthException.invalidCredential() => const AuthException(
    'Email/Nomor HP atau password salah.',
    code: 'invalid-credential',
  );

  factory AuthException.fromFirebaseCode(String code) {
    return switch (code) {
      'invalid-email' => AuthException.invalidEmail(),
      'wrong-password' => AuthException.wrongPassword(),
      'user-not-found' => AuthException.userNotFound(),
      'invalid-credential' => AuthException.invalidCredential(),
      'user-disabled' => AuthException.userDisabled(),
      'email-already-in-use' => AuthException.emailAlreadyInUse(),
      'weak-password' => AuthException.weakPassword(),
      'too-many-requests' => AuthException.tooManyRequests(),
      'network-request-failed' => AuthException.networkError(),
      _ => AuthException('Terjadi kesalahan autentikasi ($code).', code: code),
    };
  }
}

/// Exception terkait jaringan / Firestore
class NetworkException extends AppException {
  const NetworkException(super.message, {super.code});

  factory NetworkException.noConnection() => const NetworkException(
    'Tidak ada koneksi internet. Data akan disimpan sementara.',
    code: 'no-connection',
  );

  factory NetworkException.timeout() => const NetworkException(
    'Koneksi timeout. Silakan coba lagi.',
    code: 'timeout',
  );

  factory NetworkException.serverError() => const NetworkException(
    'Terjadi kesalahan server. Silakan coba lagi.',
    code: 'server-error',
  );

  factory NetworkException.rateLimited() => const NetworkException(
    'Terlalu banyak permintaan. Silakan tunggu sebentar.',
    code: 'rate-limited',
  );
}

/// Exception terkait cache Hive lokal
class CacheException extends AppException {
  const CacheException(super.message, {super.code});

  factory CacheException.readError() => const CacheException(
    'Gagal membaca data lokal.',
    code: 'cache-read-error',
  );

  factory CacheException.writeError() => const CacheException(
    'Gagal menyimpan data lokal.',
    code: 'cache-write-error',
  );

  factory CacheException.boxNotOpen() =>
      const CacheException('Storage lokal belum siap.', code: 'box-not-open');
}

/// Exception umum / data tidak valid
class DataException extends AppException {
  const DataException(super.message, {super.code});

  factory DataException.invalidData() => const DataException(
    'Data tidak valid atau tidak lengkap.',
    code: 'invalid-data',
  );

  factory DataException.notFound() =>
      const DataException('Data tidak ditemukan.', code: 'not-found');

  factory DataException.parseError() =>
      const DataException('Gagal memproses data.', code: 'parse-error');
}

/// Password yang umum digunakan dan tidak boleh dipakai
const _commonPasswords = {
  'password',
  'password123',
  'password1234',
  'qwerty',
  'qwerty123',
  'qwerty1234',
  '123456',
  '1234567',
  '12345678',
  '123456789',
  '1234567890',
  'admin',
  'admin123',
  'admin1234',
  'login',
  'login123',
  'welcome',
  'welcome123',
  'welcome1',
  'pass1234',
  'pass12345',
  'passw0rd',
  'p@ssw0rd',
  'p@ssword',
  'p4ssw0rd',
  'letmein',
  'abc123',
  'abcd1234',
  '111111',
  '222222',
  '333333',
  '000000',
  'iloveyou',
  'monkey',
  'dragon',
  'master',
  'master123',
  'changeme',
  'sunshine',
  'princess',
  'football',
  'baseball',
  'soccer',
  'batman',
  'superman',
  'trustno1',
  '123123',
  'killer',
  'harley',
  'jessica',
  'michael',
  'jennifer',
  'thunder',
  'buster',
  'trustme',
  'access',
  'access123',
  'hello',
  'hello123',
  'charlie',
  'donald',
  'loveme',
  'mustang',
  'shadow',
  'ninja',
  'zaq1zaq1',
  'password1',
  'password!',
  'growmon',
  'growmon123',
  'growmon2024',
};

/// Validasi kekuatan password
/// Returns null jika valid, error message jika tidak
String? validatePasswordStrength(String password) {
  if (password.length < 8) {
    return 'Password minimal 8 karakter.';
  }

  if (!_commonPasswords.contains(password.toLowerCase())) {
    return null;
  }

  return 'Password terlalu umum. Gunakan kombinasi yang lebih unik.';
}
