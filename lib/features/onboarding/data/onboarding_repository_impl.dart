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
import '../../../core/network/connectivity_service.dart';
import '../../../core/sync/sync_queue.dart';
import '../../../core/location/location_service.dart';


/// Implementasi [OnboardingRepository] menggunakan Firebase + Hive
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl()
    : _db = FirebaseService.instance.firestore,
      _cache = HiveCacheService.instance,
      _limiter = RateLimiter();

  final FirebaseFirestore _db;
  final HiveCacheService _cache;
  final RateLimiter _limiter;


  @override
  Future<void> saveParentProfile(ParentModel profile, {int step = 1}) async {
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline && !_limiter.allow(RateLimitKeys.updateUserProfile)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }
    try {
      debugPrint('💾 Saving parent profile to Firestore...');
      debugPrint('   UID: ${profile.uid}');
      debugPrint('   Name: ${profile.fullName}');
      debugPrint('   Step: $step');

      await _db.collection(AppConstants.colUsers).doc(profile.uid).set({
        ...profile.toMap(),
        // Hapus field lama (bahasa Indonesia) agar hanya field baru yang tersisa
        'kecamatan': FieldValue.delete(),
        'kelurahan': FieldValue.delete(),
        'onboarding_step': step,
        'onboarding_complete': step >= 3,
        FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      debugPrint('✅ Profile saved successfully!');

      await _cache.delete(
        CacheKeys.boxUserProfile,
        CacheKeys.userProfileKey(profile.uid),
      );

      debugPrint('🗑️ Cache invalidated for user: ${profile.uid}');
      
      if (profile.province != null && profile.city != null) {
        LocationService.instance.preCacheLocationsForCity(
          provinceName: profile.province!,
          cityName: profile.city!,
        );
      }
    } on FirebaseException catch (e) {
      debugPrint('❌ Failed to save profile: ${e.message}');
      throw NetworkException(
        'Gagal menyimpan profil (step $step): ${e.message}',
      );
    }
  }

  @override
  Future<ParentModel?> getParentProfile(String uid) async {
    final cached = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxUserProfile,
      CacheKeys.userProfileKey(uid),
    );
    if (cached != null) {
      final model = ParentModel.fromMap(cached, uid);
      if (model.province != null && model.city != null) {
        LocationService.instance.isCityCached(model.city!).then((isCached) {
          if (!isCached) {
            LocationService.instance.preCacheLocationsForCity(
              provinceName: model.province!,
              cityName: model.city!,
            );
          }
        });
      }
      return model;
    }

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
      if (model.province != null && model.city != null) {
        LocationService.instance.isCityCached(model.city!).then((isCached) {
          if (!isCached) {
            LocationService.instance.preCacheLocationsForCity(
              provinceName: model.province!,
              cityName: model.city!,
            );
          }
        });
      }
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


  @override
  Future<String> addChild(ChildModel child) async {
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline && !_limiter.allow(RateLimitKeys.saveChildData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    final docId = child.id.isNotEmpty
        ? child.id
        : _db.collection(AppConstants.colUsers).doc(child.parentUid).collection(AppConstants.colChildren).doc().id;

    final childWithId = child.copyWith(id: docId);

    if (isOnline) {
      try {
        final docRef = _db
            .collection(AppConstants.colUsers)
            .doc(child.parentUid)
            .collection(AppConstants.colChildren)
            .doc(docId);

        await docRef.set({
          ...childWithId.toMap(),
          FirestoreSchema.fChildId: docId,
          FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        });

        await _cache.delete(
          CacheKeys.boxChildrenCache,
          CacheKeys.childrenKey(child.parentUid),
        );
        return docId;
      } catch (_) {
      }
    }

    await _saveChildOffline(childWithId, docId);
    return docId;
  }

  @override
  Future<void> updateChild(ChildModel child) async {
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline && !_limiter.allow(RateLimitKeys.saveChildData)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }


    if (isOnline) {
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
          // Hapus field lama agar hanya field baru yang tersisa
          'birth_place': FieldValue.delete(),
          'kecamatan': FieldValue.delete(),
          'kelurahan': FieldValue.delete(),
          FirestoreSchema.fUpdatedAt: FieldValue.serverTimestamp(),
        });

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
        return;
      } catch (_) {
      }
    }

    await _updateChildOffline(child);
  }

  /// Helper untuk menyimpan data anak baru secara offline ke Hive cache dan Sync Queue
  Future<void> _saveChildOffline(ChildModel child, String docId) async {
    final path = '${AppConstants.colUsers}/${child.parentUid}/${AppConstants.colChildren}/$docId';

    final op = SyncOperation(
      id: 'child_create_$docId',
      type: SyncOperationType.createChild,
      payload: {
        ...child.toCacheMap(),
        FirestoreSchema.fCreatedAt: DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(child.parentUid),
    ) ?? [];

    final List<Map<String, dynamic>> updated = List.from(cached);
    updated.add(child.toCacheMap());

    await _cache.set(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(child.parentUid),
      updated,
      ttl: CacheKeys.ttlOneHour,
    );
  }

  /// Helper untuk menyimpan update data anak secara offline ke Hive cache dan Sync Queue
  Future<void> _updateChildOffline(ChildModel child) async {
    final path = '${AppConstants.colUsers}/${child.parentUid}/${AppConstants.colChildren}/${child.id}';

    final op = SyncOperation(
      id: 'child_update_${child.id}',
      type: SyncOperationType.updateChild,
      payload: {
        ...child.toCacheMap(),
        FirestoreSchema.fUpdatedAt: DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(child.parentUid),
    ) ?? [];

    final List<Map<String, dynamic>> updated = List.from(cached);
    updated.removeWhere((item) => item[FirestoreSchema.fChildId] == child.id || item['id'] == child.id);
    updated.add(child.toCacheMap());

    await _cache.set(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(child.parentUid),
      updated,
      ttl: CacheKeys.ttlOneHour,
    );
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
    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      try {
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
        return;
      } on FirebaseException catch (e) {
        throw NetworkException('Gagal menghapus data anak: ${e.message}');
      }
    }

    await _deleteChildOffline(parentUid, childId);
  }

  Future<void> _deleteChildOffline(String parentUid, String childId) async {
    final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId';

    final op = SyncOperation(
      id: 'child_delete_$childId',
      type: SyncOperationType.deleteChild,
      payload: {
        'child_id': childId,
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(parentUid),
    ) ?? [];

    final List<Map<String, dynamic>> updated = List.from(cached);
    updated.removeWhere((item) => item[FirestoreSchema.fChildId] == childId || item['id'] == childId);

    await _cache.set(
      CacheKeys.boxChildrenCache,
      CacheKeys.childrenKey(parentUid),
      updated,
      ttl: CacheKeys.ttlOneHour,
    );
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
