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

  /// Ubah password untuk user yang sedang login
  /// Memerlukan reauthentication dengan password saat ini
  Future<void> changePassword(String currentPassword, String newPassword);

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

  /// Kirim email verifikasi ke user saat ini
  Future<void> sendEmailVerification();

  /// Check apakah email user sudah terverifikasi
  bool isEmailVerified();

  /// Apply action code (untuk verifikasi email dari link)
  Future<void> applyActionCode(String code);

  /// Check action code (untuk verifikasi email dari link)
  Future<void> checkActionCode(String code);

  /// Get user role by UID
  Future<String> getUserRole(String uid);

  /// Check if user exists in Firestore (for splash/navigation)
  /// Returns null if user doesn't exist or not logged in
  Future<String?> getCurrentUserRole();

  /// Get current user email
  String? getCurrentUserEmail();

  /// Get current user ID
  String? getCurrentUserId();

  /// Reload current user
  Future<void> reloadCurrentUser();

  /// Verify password reset code
  Future<String> verifyPasswordResetCode(String oobCode);

  /// Confirm password reset with new password
  Future<void> confirmPasswordReset(String oobCode, String newPassword);

  /// Re-authenticate user with password
  Future<void> reauthenticateWithPassword(String password);

  /// Send email change verification to new email
  Future<void> verifyBeforeUpdateEmail(String newEmail);
}
