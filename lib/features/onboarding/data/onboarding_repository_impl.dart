import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/network/rate_limiter.dart';
import '../../../shared/models/child_model.dart';
import '../../../shared/models/parent_model.dart';
import '../domain/onboarding_repository.dart';

/// Implementasi [OnboardingRepository] menggunakan Firebase + Hive
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl()
    : _db = FirebaseService.instance.firestore,
      _cache = HiveCacheService.instance,
      _limiter = RateLimiter();

  final FirebaseFirestore _db;
  final HiveCacheService _cache;
  final RateLimiter _limiter;

  // ─── Parent Profile ──────────────────────────────────────────

  @override
  Future<void> saveParentProfile(ParentModel profile, {int step = 1}) async {
    if (!_limiter.allow(RateLimitKeys.updateUserProfile)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }
    try {
      debugPrint('💾 Saving parent profile to Firestore...');
      debugPrint('   UID: ${profile.uid}');
      debugPrint('   Name: ${profile.fullName}');
      debugPrint('   Step: $step');

      await _db.collection(AppConstants.colUsers).doc(profile.uid).set({
        ...profile.toMap(),
        'onboarding_step': step,
        'onboarding_complete': step >= 3,
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('✅ Profile saved successfully!');

      // Invalidate cache setelah update
      await _cache.delete(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(profile.uid),
      );

      debugPrint('🗑️ Cache invalidated for user: ${profile.uid}');
    } on FirebaseException catch (e) {
      debugPrint('❌ Failed to save profile: ${e.message}');
      throw NetworkException(
        'Gagal menyimpan profil (step $step): ${e.message}',
      );
    }
  }

  @override
  Future<ParentModel?> getParentProfile(String uid) async {
    // Coba cache dulu
    final cached = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxUserProfile,
      CacheKeys.userProfileKey(uid),
    );
    if (cached != null) return ParentModel.fromMap(cached, uid);

    try {
      final doc = await _db.collection(AppConstants.colUsers).doc(uid).get();
      if (!doc.exists) return null;
      final model = ParentModel.fromDoc(doc);
      await _cache.set(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(uid),
        model.toMap(),
        ttl: CacheKeys.ttlOneHour,
      );
      return model;
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil profil: ${e.message}');
    }
  }

  @override
  Future<bool> isParentProfileComplete(String uid) async {
    final profile = await getParentProfile(uid);
    return profile?.isProfileComplete ?? false;
  }

  // ─── Child CRUD ───────────────────────────────────────────────

  @override
  Future<String> addChild(ChildModel child) async {
    if (!_limiter.allow(RateLimitKeys.saveChildData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }
    try {
      final docRef =
          _db
              .collection(AppConstants.colUsers)
              .doc(child.parentUid)
              .collection(AppConstants.colChildren)
              .doc();

      await docRef.set({
        ...child.toMap(),
        FirestoreSchema.fChildId: docRef.id,
        FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
      });

      // Invalidate children cache
      await _cache.delete(
        CacheKeys.boxChildrenCache,
        CacheKeys.childrenKey(child.parentUid),
      );
      return docRef.id;
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal menambah data anak: ${e.message}');
    }
  }

  @override
  Future<void> updateChild(ChildModel child) async {
    if (!_limiter.allow(RateLimitKeys.saveChildData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }
    try {
      await _db
          .collection(AppConstants.colUsers)
          .doc(child.parentUid)
          .collection(AppConstants.colChildren)
          .doc(child.id)
          .update({
            ...child.toMap(),
            FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
          });
      await _cache.delete(
        CacheKeys.boxChildrenCache,
        CacheKeys.childrenKey(child.parentUid),
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal update data anak: ${e.message}');
    }
  }

  @override
  Future<void> deleteChild(String parentUid, String childId) async {
    try {
      // Soft delete: set flag 'deleted: true'
      await _db
          .collection(AppConstants.colUsers)
          .doc(parentUid)
          .collection(AppConstants.colChildren)
          .doc(childId)
          .update({
            'deleted': true,
            FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
          });
      await _cache.delete(
        CacheKeys.boxChildrenCache,
        CacheKeys.childrenKey(parentUid),
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal menghapus data anak: ${e.message}');
    }
  }

  @override
  Stream<List<ChildModel>> watchChildren(String parentUid) {
    return _db
        .collection(AppConstants.colUsers)
        .doc(parentUid)
        .collection(AppConstants.colChildren)
        .where('deleted', isEqualTo: false)
        .orderBy(FirestoreSchema.fCreatedAt, descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(ChildModel.fromDoc).toList());
  }

  @override
  Future<ChildModel?> getChild(String parentUid, String childId) async {
    try {
      final doc =
          await _db
              .collection(AppConstants.colUsers)
              .doc(parentUid)
              .collection(AppConstants.colChildren)
              .doc(childId)
              .get();
      if (!doc.exists) return null;
      return ChildModel.fromDoc(doc);
    } catch (_) {
      return null;
    }
  }
}
