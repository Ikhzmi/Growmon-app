import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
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
        final snap = await _firestore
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
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthException.fromFirebaseCode(e.code);
    }
  }

  @override
  Future<void> logout() async {
    try {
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
      final doc = await _firestore
          .collection(AppConstants.colUsers)
          .doc(uid)
          .get();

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
}
