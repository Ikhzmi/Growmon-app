import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/network/rate_limiter.dart';
import '../../../core/utils/zscore_calculator.dart';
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
      final childRef = _db
          .collection(AppConstants.colUsers)
          .doc(child.parentUid)
          .collection(AppConstants.colChildren)
          .doc(child.id);

      final oldDoc = await childRef.get();
      String? oldGender;
      if (oldDoc.exists) {
        final data = oldDoc.data();
        if (data != null) {
          oldGender = data['gender'] as String?;
        }
      }

      await childRef.update({
        ...child.toMap(),
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      });

      // Recalculate Z-scores for all growth records if gender is updated
      if (oldGender != null && oldGender != child.gender) {
        final recordsSnap = await childRef.collection('growth_records').get();

        for (final doc in recordsSnap.docs) {
          final data = doc.data();
          final double? weightKg = (data[FirestoreSchema.fWeightKg] as num?)?.toDouble();
          final double? heightCm = (data[FirestoreSchema.fHeightCm] as num?)?.toDouble();
          final int? ageMonths = (data[FirestoreSchema.fAgeMonths] as num?)?.toInt();

          if (weightKg != null && heightCm != null && ageMonths != null) {
            final zWfa = ZScoreCalculator.instance.calculateZScore(
              indicator: 'BB_per_U',
              gender: child.gender,
              ageMonths: ageMonths,
              value: weightKg,
            );

            final zLhfa = ZScoreCalculator.instance.calculateZScore(
              indicator: 'PB_per_U',
              gender: child.gender,
              ageMonths: ageMonths,
              value: heightCm,
            );

            final zWfl = ZScoreCalculator.instance.calculateZScoreWeightForHeight(
              gender: child.gender,
              weightKg: weightKg,
              heightCm: heightCm,
            );

            final String? nutritionStatus = zWfa != null
                ? _mapStatusToString(ZScoreCalculator.instance.interpretWeightForAge(zWfa).status)
                : null;

            await doc.reference.update({
              FirestoreSchema.fZscoreWfa: zWfa,
              FirestoreSchema.fZscoreLhfa: zLhfa,
              FirestoreSchema.fZscoreWfl: zWfl,
              FirestoreSchema.fNutritionalStatus: nutritionStatus,
            });
          }
        }
      }

      await _cache.delete(
        CacheKeys.boxChildrenCache,
        CacheKeys.childrenKey(child.parentUid),
      );
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal update data anak: ${e.message}');
    }
  }

  String _mapStatusToString(NutritionalStatus status) {
    return switch (status) {
      NutritionalStatus.severelyUnderweight ||
      NutritionalStatus.severelyWasted ||
      NutritionalStatus.severelyStunted => 'severe',
      NutritionalStatus.underweight ||
      NutritionalStatus.wasted ||
      NutritionalStatus.stunted => 'under',
      NutritionalStatus.overweightRisk ||
      NutritionalStatus.possibleOverweight => 'risk',
      NutritionalStatus.overweight => 'over',
      NutritionalStatus.obese => 'obese',
      NutritionalStatus.tallStature => 'tall',
      NutritionalStatus.normal => 'good',
    };
  }

  @override
  Future<void> deleteChild(String parentUid, String childId) async {
    try {
      // Hard delete: permanently remove from Firestore
      await _db
          .collection(AppConstants.colUsers)
          .doc(parentUid)
          .collection(AppConstants.colChildren)
          .doc(childId)
          .delete();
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
