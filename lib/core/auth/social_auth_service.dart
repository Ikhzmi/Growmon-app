import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service untuk menangani social authentication (Google)
class SocialAuthService {
  SocialAuthService._();
  static final instance = SocialAuthService._();

  final _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: '724207295483-1jjrl9li81su34vul0g74vk7avgj61lo.apps.googleusercontent.com',
  );

  // ─── Google Sign In ──────────────────────────────────────

  Future<UserCredential?> signInWithGoogle() async {
    try {
      await _googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    } on FirebaseAuthException {
      rethrow;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('sign_in_canceled') || msg.contains('canceled')) {
        return null;
      }
      if (msg.contains('network_error')) {
        throw Exception('Koneksi internet tidak stabil.');
      }
      if (msg.contains('sign_in_failed') || msg.contains('ApiException: 10')) {
        throw Exception('Konfigurasi Google belum lengkap (SHA-1/Client ID).');
      }
      throw Exception('Gagal menghubungi layanan Google.');
    }
  }

  // ─── Helper Methods ──────────────────────────────────────

  String? getPhotoUrl(UserCredential credential) {
    final user = credential.user;
    if (user?.photoURL != null) {
      final photoUrl = user!.photoURL!;
      if (photoUrl.contains('googleusercontent.com')) {
        return photoUrl.replaceAll(RegExp(r's\d+-c'), 's200-c');
      }
      return photoUrl;
    }
    return null;
  }

  String? getDisplayName(UserCredential credential) {
    return credential.user?.displayName;
  }

  String? getEmail(UserCredential credential) {
    return credential.user?.email;
  }

  /// Sign out from Google (called during app logout)
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
}
