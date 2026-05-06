import 'package:firebase_auth/firebase_auth.dart';
import '../../../shared/models/parent_model.dart';

/// Interface repository autentikasi
/// Implementasi: [AuthRepositoryImpl]
abstract class AuthRepository {
  /// Stream perubahan state login/logout
  Stream<User?> get authStateChanges;

  /// Register dengan email + password
  /// Setelah berhasil, simpan nomor HP ke Firestore
  Future<User> register({
    required String email,
    required String password,
    required String phone,
    required String fullName,
  });

  /// Login dengan email atau nomor HP
  /// Jika [emailOrPhone] berformat HP → query Firestore untuk cari email
  Future<User> login({required String emailOrPhone, required String password});

  /// Reset password via email
  Future<void> resetPassword(String email);

  /// Logout + clear cache lokal
  Future<void> logout();

  /// Ambil profil user saat ini dari Firestore
  Future<ParentModel?> getCurrentUserProfile();

  /// Update profil user
  Future<void> updateProfile(ParentModel profile);

  /// Simpan FCM token ke Firestore
  Future<void> updateFcmToken(String token);

  /// Sign in dengan Google
  Future<User?> signInWithGoogle();
}
