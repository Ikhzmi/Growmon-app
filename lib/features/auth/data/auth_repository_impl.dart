import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/auth/social_auth_service.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/sync/sync_queue.dart';
import '../../../shared/models/parent_model.dart';
import '../domain/auth_repository.dart';
import '../presentation/providers/auth_provider.dart';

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
      if (!_isValidPhone(phone)) {
        throw const AuthException(
          'Format nomor HP tidak valid. Gunakan format 08xxxxxxxxxx.',
        );
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      await user.sendEmailVerification();

      final profile = ParentModel(
        uid: user.uid,
        fullName: fullName,
        phone: phone,
        role: AppConstants.roleParent,
      );

      await _firestore.collection(AppConstants.colUsers).doc(user.uid).set({
        ...profile.toMap(),
        'email': email,
        'email_verified': false,
        FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      });

      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Registrasi gagal. Silakan coba lagi.');
    }
  }

  @override
  Future<User> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      String email = emailOrPhone.trim();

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
      throw AuthException('Login gagal. Silakan coba lagi.');
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      final actionCodeSettings = ActionCodeSettings(
        url: 'https://growmon-app.web.app/__/auth/action?email=${Uri.encodeComponent(email.trim())}',
        androidPackageName: 'com.growmon.app',
        androidInstallApp: true,
        androidMinimumVersion: '21',
        iOSBundleId: 'com.growmon.app',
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

      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal mengubah kata sandi. Silakan coba lagi.');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _socialAuth.signOut();

      await _auth.signOut();

      await _cache.clearBox(CacheKeys.boxChildrenCache);
      await _cache.clearBox(CacheKeys.boxGrowthCache);
      await _cache.clearBox(CacheKeys.boxUserProfile);
      await _cache.clearBox(CacheKeys.boxKpspData);
      await _cache.clearBox(CacheKeys.boxAdminDashboard);
      await _cache.clearBox(CacheKeys.boxSyncQueue);
      await _cache.clearBox(CacheKeys.boxNotifications);
    } catch (e) {
      throw AuthException('Logout gagal. Silakan coba lagi.');
    }
  }

  @override
  Future<ParentModel?> getCurrentUserProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    try {
      final cached = await _cache.get<Map<String, dynamic>>(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(uid),
      );
      if (cached != null) {
        return ParentModel.fromMap(cached, uid);
      }

      final doc =
          await _firestore.collection(AppConstants.colUsers).doc(uid).get();

      if (!doc.exists) return null;

      final profile = ParentModel.fromDoc(doc);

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
    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      try {
        await _firestore
            .collection(AppConstants.colUsers)
            .doc(profile.uid)
            .update({
              ...profile.toMap(),
              // Hapus field lama (bahasa Indonesia) agar hanya field baru yang tersisa
              'kecamatan': FieldValue.delete(),
              'kelurahan': FieldValue.delete(),
              FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
            });

        await _cache.delete(
          CacheKeys.boxUserProfile,
          CacheKeys.userProfileKey(profile.uid),
        );
        return;
      } on FirebaseException catch (e) {
        throw NetworkException('Gagal update profil: ${e.message}');
      }
    }

    await _updateProfileOffline(profile);
  }

  Future<void> _updateProfileOffline(ParentModel profile) async {
    final path = '${AppConstants.colUsers}/${profile.uid}';

    final op = SyncOperation(
      id: 'user_profile_update_${profile.uid}',
      type: SyncOperationType.updateUserProfile,
      payload: {
        ...profile.toMap(),
        FirestoreSchema.fUpdatedAt: DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    await _cache.set(
      CacheKeys.boxUserProfile,
      CacheKeys.userProfileKey(profile.uid),
      profile.toMap(),
      ttl: CacheKeys.ttlOneHour,
    );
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
    }
  }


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


  @override
  Future<User?> signInWithGoogle() async {
    try {
      final userCredential = await _socialAuth.signInWithGoogle();
      if (userCredential == null) return null;

      final user = userCredential.user;
      if (user == null) return null;

      final doc =
          await _firestore
              .collection(AppConstants.colUsers)
              .doc(user.uid)
              .get();

      if (!doc.exists) {
        final photoUrl = _socialAuth.getPhotoUrl(userCredential);
        final displayName =
            _socialAuth.getDisplayName(userCredential) ?? 'User';
        final email = _socialAuth.getEmail(userCredential) ?? '';

        final profile = ParentModel(
          uid: user.uid,
          fullName: displayName,
          phone: '',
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
      throw AuthException(cleanErrorMessage(e));
    }
  }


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
      throw AuthException('Gagal mengirim email verifikasi. Silakan coba lagi.');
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
      throw AuthException('Gagal verifikasi email. Silakan coba lagi.');
    }
  }

  @override
  Future<void> checkActionCode(String code) async {
    try {
      await _auth.checkActionCode(code);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal memeriksa kode. Silakan coba lagi.');
    }
  }

  @override
  Future<String> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection(AppConstants.colUsers).doc(uid).get();
      if (!doc.exists) return 'parent';
      return doc.data()?[FirestoreSchema.fRole] as String? ?? 'parent';
    } catch (_) {
      return 'parent';
    }
  }

  @override
  Future<String?> getCurrentUserRole() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      final doc = await _firestore.collection(AppConstants.colUsers).doc(user.uid).get();
      if (!doc.exists) return null;
      return doc.data()?[FirestoreSchema.fRole] as String? ?? 'parent';
    } catch (_) {
      return null;
    }
  }

  @override
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  @override
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  @override
  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  @override
  Future<String> verifyPasswordResetCode(String oobCode) async {
    try {
      return await _auth.verifyPasswordResetCode(oobCode);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal verifikasi kode reset. Silakan coba lagi.');
    }
  }

  @override
  Future<void> confirmPasswordReset(String oobCode, String newPassword) async {
    try {
      await _auth.confirmPasswordReset(code: oobCode, newPassword: newPassword);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal reset password. Silakan coba lagi.');
    }
  }

  @override
  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('Sesi login tidak valid. Silakan login ulang.');
    }
    final email = user.email;
    if (email == null) {
      throw const AuthException('Email tidak ditemukan.');
    }
    try {
      final credential = EmailAuthProvider.credential(email: email, password: password);
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal autentikasi ulang. Silakan coba lagi.');
    }
  }

  @override
  Future<void> verifyBeforeUpdateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException('Sesi login tidak valid. Silakan login ulang.');
    }
    try {
      await user.verifyBeforeUpdateEmail(newEmail);
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    } catch (e) {
      throw AuthException('Gagal mengirim link verifikasi email. Silakan coba lagi.');
    }
  }
}
