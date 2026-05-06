import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service untuk menangani social authentication (Google)
class SocialAuthService {
  SocialAuthService._();
  static final instance = SocialAuthService._();

  final _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  // ─── Google Sign In ──────────────────────────────────────

  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Sign out first to force account selection
      await _googleSignIn.signOut();

      // Trigger Google Sign In flow with account picker
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      // Obtain auth details
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      throw Exception('Google Sign In failed: $e');
    }
  }

  // ─── Helper Methods ──────────────────────────────────────

  String? getPhotoUrl(UserCredential credential) {
    final user = credential.user;
    if (user?.photoURL != null) {
      // Get high quality photo for Google
      final photoUrl = user!.photoURL!;
      if (photoUrl.contains('googleusercontent.com')) {
        // Replace size parameter for higher quality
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
