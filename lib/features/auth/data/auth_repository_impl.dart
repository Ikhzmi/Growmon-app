import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/auth/social_auth_service.dart';
import '../../../shared/models/parent_model.dart';
import '../domain/auth_repository.dart';

/// Implementasi [AuthRepository] menggunakan Firebase Auth + Firestore
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl() {
    _auth = FirebaseService.instance.auth;
    _firestore = FirebaseService.instance.firestore;
    _cache = HiveCacheService.instance;
  }

  late final FirebaseAuth _auth;
  late final FirebaseFirestore _firestore;
  late final HiveCacheService _cache;
  final _socialAuth = SocialAuthService.instance;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  Future<User> register({
    required String email,
    required String password,
    required String phone,
    required String fullName,
  }) async {
    try {
      // Validasi format HP
      if (!_isValidPhone(phone)) {
        throw const AuthException(
          'Format nomor HP tidak valid. Gunakan format 08xxxxxxxxxx.',
        );
      }

      // Buat akun Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      // Kirim email verifikasi
      await user.sendEmailVerification();

      // Simpan profil awal ke Firestore (termasuk email untuk reverse-lookup via HP)
      final profile = ParentModel(
        uid: user.uid,
        fullName: fullName,
        phone: phone,
        role: AppConstants.roleParent,
      );

      await _firestore.collection(AppConstants.colUsers).doc(user.uid).set({
        ...profile.toMap(),
        'email': email, // disimpan untuk reverse-lookup saat login via HP
        'email_verified': false, // flag untuk tracking verifikasi
        FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      });

      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Registrasi gagal: ${e.toString()}');
    }
  }

  @override
  Future<User> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      String email = emailOrPhone.trim();

      // Jika input adalah nomor HP, cari email di Firestore
      if (_isPhoneNumber(emailOrPhone)) {
        final phone = _normalizePhone(emailOrPhone);
        final snap =
            await _firestore
                .collection(AppConstants.colUsers)
                .where(FirestoreSchema.fPhone, isEqualTo: phone)
                .limit(1)
                .get();

        if (snap.docs.isEmpty) {
          throw AuthException.phoneNotFound();
        }
        final docData = snap.docs.first.data();
        email = docData['email'] as String? ?? emailOrPhone;
      }

      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return credential.user!;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Login gagal: ${e.toString()}');
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      // Konfigurasi action code untuk reset password
      // Gunakan Firebase default auth action URL
      final actionCodeSettings = ActionCodeSettings(
        // Firebase Auth akan generate URL dengan format: /__/auth/action?mode=resetPassword&oobCode=xxx
        url: 'https://growmon-app.web.app/__/auth/action?email=${Uri.encodeComponent(email.trim())}',
        // App bundle/package untuk deep linking
        androidPackageName: 'com.growmon.app',
        androidInstallApp: true,
        androidMinimumVersion: '21',
        // Handle di iOS juga
        iOSBundleId: 'com.growmon.app',
        // Buka di app, bukan browser
        handleCodeInApp: true,
      );

      await _auth.sendPasswordResetEmail(
        email: email.trim(),
        actionCodeSettings: actionCodeSettings,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    }
  }

  @override
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw const AuthException('Sesi login tidak valid. Silakan login ulang.');
      }

      final email = user.email;
      if (email == null) {
        throw const AuthException('Email tidak ditemukan.');
      }

      // Step 1: Reauthenticate dengan password saat ini
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // Step 2: Update ke password baru
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal mengubah kata sandi: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      // Sign out from Google if user signed in with Google
      await _socialAuth.signOut();

      // Sign out from Firebase Auth
      await _auth.signOut();

      // Clear semua cache Hive lokal
      await _cache.clearBox(CacheKeys.boxChildrenCache);
      await _cache.clearBox(CacheKeys.boxGrowthCache);
      await _cache.clearBox(CacheKeys.boxUserProfile);
    } catch (e) {
      throw AuthException('Logout gagal: ${e.toString()}');
    }
  }

  @override
  Future<ParentModel?> getCurrentUserProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    try {
      // Coba dari cache dulu
      final cached = await _cache.get<Map<String, dynamic>>(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(uid),
      );
      if (cached != null) {
        return ParentModel.fromMap(cached, uid);
      }

      // Fetch dari Firestore
      final doc =
          await _firestore.collection(AppConstants.colUsers).doc(uid).get();

      if (!doc.exists) return null;

      final profile = ParentModel.fromDoc(doc);

      // Simpan ke cache (1 jam)
      await _cache.set(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(uid),
        profile.toMap(),
        ttl: CacheKeys.ttlOneHour,
      );

      return profile;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateProfile(ParentModel profile) async {
    try {
      await _firestore
          .collection(AppConstants.colUsers)
          .doc(profile.uid)
          .update({
            ...profile.toMap(),
            FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
          });

      // Invalidate cache
      await _cache.delete(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(profile.uid),
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal update profil: ${e.message}');
    }
  }

  @override
  Future<void> updateFcmToken(String token) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _firestore.collection(AppConstants.colUsers).doc(uid).update({
        FirestoreSchema.fFcmToken: token,
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Silent fail — FCM token tidak kritis
    }
  }

  // ─── Helpers ─────────────────────────────────────────────

  bool _isPhoneNumber(String input) {
    return input.startsWith('0') || input.startsWith('+62');
  }

  bool _isValidPhone(String phone) {
    final normalized = _normalizePhone(phone);
    return RegExp(r'^08\d{8,12}$').hasMatch(normalized);
  }

  String _normalizePhone(String phone) {
    if (phone.startsWith('+62')) {
      return '0${phone.substring(3)}';
    }
    return phone;
  }

  // ─── Social Auth ─────────────────────────────────────────────

  @override
  Future<User?> signInWithGoogle() async {
    try {
      final userCredential = await _socialAuth.signInWithGoogle();
      if (userCredential == null) return null;

      final user = userCredential.user;
      if (user == null) return null;

      // Cek apakah user sudah ada di Firestore
      final doc =
          await _firestore
              .collection(AppConstants.colUsers)
              .doc(user.uid)
              .get();

      if (!doc.exists) {
        // User baru, buat profil
        final photoUrl = _socialAuth.getPhotoUrl(userCredential);
        final displayName =
            _socialAuth.getDisplayName(userCredential) ?? 'User';
        final email = _socialAuth.getEmail(userCredential) ?? '';

        final profile = ParentModel(
          uid: user.uid,
          fullName: displayName,
          phone: '', // Akan diisi saat onboarding
          role: AppConstants.roleParent,
        );

        await _firestore.collection(AppConstants.colUsers).doc(user.uid).set({
          ...profile.toMap(),
          'email': email,
          'photo_url': photoUrl,
          'auth_provider': 'google',
          FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
          FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
        });
      } else {
        // User sudah ada, update photo URL jika ada
        final photoUrl = _socialAuth.getPhotoUrl(userCredential);
        if (photoUrl != null) {
          await _firestore
              .collection(AppConstants.colUsers)
              .doc(user.uid)
              .update({
                'photo_url': photoUrl,
                FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
              });
        }
      }

      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      throw AuthException(msg);
    }
  }

  // ─── Email Verification ─────────────────────────────────────────

  @override
  Future<void> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw const AuthException('User tidak ditemukan. Silakan login ulang.');
      }
      await user.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal mengirim email verifikasi: ${e.toString()}');
    }
  }

  @override
  bool isEmailVerified() {
    final user = _auth.currentUser;
    return user?.emailVerified ?? false;
  }

  @override
  Future<void> applyActionCode(String code) async {
    try {
      await _auth.applyActionCode(code);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal verifikasi email: ${e.toString()}');
    }
  }
}
