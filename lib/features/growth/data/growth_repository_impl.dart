import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/network/rate_limiter.dart';
import '../../../core/utils/zscore_calculator.dart';
import '../../../shared/models/child_model.dart';
import '../../../shared/models/growth_data_model.dart';
import '../domain/growth_repository.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/sync/sync_queue.dart';


/// Implementasi GrowthRepository
/// Key feature: Z-Score kalkulasi otomatis sebelum save ke Firestore
class GrowthRepositoryImpl implements GrowthRepository {
  GrowthRepositoryImpl()
    : _db = FirebaseService.instance.firestore,
      _cache = HiveCacheService.instance,
      _limiter = RateLimiter(),
      _zscore = ZScoreCalculator.instance;

  final FirebaseFirestore _db;
  final HiveCacheService _cache;
  final RateLimiter _limiter;
  final ZScoreCalculator _zscore;

  CollectionReference<Map<String, dynamic>> _growthCol(
    String parentUid,
    String childId,
  ) => _db
      .collection(AppConstants.colUsers)
      .doc(parentUid)
      .collection(AppConstants.colChildren)
      .doc(childId)
      .collection(AppConstants.colGrowthRecords);


  @override
  Future<String> saveGrowthRecord(GrowthDataModel record) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    final enriched = await _enrichWithZScore(record);

    final parentUid = FirebaseService.instance.auth.currentUser?.uid;
    if (parentUid == null) {
      throw NetworkException('Sesi tidak ditemukan. Silakan login ulang.');
    }

    final isOnline = ConnectivityService.instance.currentStatus;
    final docId = record.id.isNotEmpty ? record.id : DateTime.now().millisecondsSinceEpoch.toString();

    if (isOnline) {
      try {
        await _growthCol(parentUid, enriched.childId).doc(docId).set({
          ...enriched.toMap(),
          FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        });

        await _invalidateCache(enriched.childId);
        return docId;
      } catch (_) {
      }
    }

    await _saveOffline(parentUid, enriched.childId, docId, enriched);
    return docId;
  }

  /// Simpan dengan parentUid eksplisit (versi yang lebih akurat)
  Future<String> saveRecord({
    required String parentUid,
    required ChildModel child,
    required double weightKg,
    required double heightCm,
    double? headCircCm,
  }) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    final ageMonths = child.ageMonths;
    final gender = child.gender;

    final zWfa = _zscore.calculateZScore(
      indicator: 'BB_per_U',
      gender: gender,
      ageMonths: ageMonths,
      value: weightKg,
    );
    final zLhfa = _zscore.calculateZScore(
      indicator: 'PB_per_U',
      gender: gender,
      ageMonths: ageMonths,
      value: heightCm,
    );
    final zWfl = _zscore.calculateZScoreWeightForHeight(
      gender: gender,
      weightKg: weightKg,
      heightCm: heightCm,
    );

    final nutritionStatus =
        zWfa != null
            ? _mapStatusToString(_zscore.interpretWeightForAge(zWfa).status)
            : null;

    final record = GrowthDataModel(
      id: '',
      childId: child.id,
      measuredAt: DateTime.now(),
      ageMonths: ageMonths,
      weightKg: weightKg,
      heightCm: heightCm,
      headCircCm: headCircCm,
      zscoreWfa: zWfa,
      zscoreLhfa: zLhfa,
      zscoreWfl: zWfl,
      nutritionalStatus: nutritionStatus,
    );

    final isOnline = ConnectivityService.instance.currentStatus;
    final docId = DateTime.now().millisecondsSinceEpoch.toString();
    final recordWithId = record.copyWith(id: docId);

    if (isOnline) {
      try {
        final docRef = _growthCol(parentUid, child.id).doc(docId);
        await docRef.set({
          ...recordWithId.toMap(),
          FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        });

        await _invalidateCache(child.id);
        return docId;
      } catch (_) {
      }
    }

    await _saveOffline(parentUid, child.id, docId, recordWithId);
    return docId;
  }

  /// Update record pertumbuhan yang sudah ada
  Future<bool> updateRecord({
    required String parentUid,
    required String childId,
    required String recordId,
    required double weightKg,
    required double heightCm,
    double? headCircCm,
    int? ageMonths,
    String? gender,
  }) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    // Ambil record existing untuk dapat gender & ageMonths
    int useAgeMonths = ageMonths ?? 0;
    String useGender = gender ?? 'L';

    if (ageMonths == null || gender == null) {
      final existing = await _growthCol(parentUid, childId).doc(recordId).get();
      if (existing.exists) {
        final data = existing.data();
        useAgeMonths = ageMonths ?? (data?[FirestoreSchema.fAgeMonths] as num?)?.toInt() ?? 0;
        useGender = gender ?? 'L';
      }
    }

    // Hitung ulang Z-Score
    final zWfa = _zscore.calculateZScore(
      indicator: 'BB_per_U',
      gender: useGender,
      ageMonths: useAgeMonths,
      value: weightKg,
    );
    final zLhfa = _zscore.calculateZScore(
      indicator: 'PB_per_U',
      gender: useGender,
      ageMonths: useAgeMonths,
      value: heightCm,
    );
    final zWfl = _zscore.calculateZScoreWeightForHeight(
      gender: useGender,
      weightKg: weightKg,
      heightCm: heightCm,
    );

    final nutritionStatus =
        zWfa != null
            ? _mapStatusToString(_zscore.interpretWeightForAge(zWfa).status)
            : null;

    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      try {
        await _growthCol(parentUid, childId).doc(recordId).update({
          FirestoreSchema.fWeightKg: weightKg,
          FirestoreSchema.fHeightCm: heightCm,
          FirestoreSchema.fHeadCircCm: headCircCm,
          FirestoreSchema.fZscoreWfa: zWfa,
          FirestoreSchema.fZscoreLhfa: zLhfa,
          FirestoreSchema.fZscoreWfl: zWfl,
          FirestoreSchema.fNutritionalStatus: nutritionStatus,
          'updated_at': FieldValue.serverTimestamp(),
        });

        await _invalidateCache(childId);
        return true;
      } catch (e) {
        // Fall through to offline mode
      }
    }

    await _updateOffline(parentUid, childId, recordId, weightKg, heightCm, headCircCm, zWfa, zLhfa, zWfl, nutritionStatus);
    return true;
  }

  Future<void> _updateOffline(
    String parentUid,
    String childId,
    String recordId,
    double weightKg,
    double heightCm,
    double? headCircCm,
    double? zWfa,
    double? zLhfa,
    double? zWfl,
    String? nutritionStatus,
  ) async {
    final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId/${AppConstants.colGrowthRecords}/$recordId';

    final op = SyncOperation(
      id: 'growth_update_$recordId',
      type: SyncOperationType.updateGrowthRecord,
      payload: {
        'child_id': childId,
        'record_id': recordId,
        FirestoreSchema.fWeightKg: weightKg,
        FirestoreSchema.fHeightCm: heightCm,
        FirestoreSchema.fHeadCircCm: headCircCm,
        FirestoreSchema.fZscoreWfa: zWfa,
        FirestoreSchema.fZscoreLhfa: zLhfa,
        FirestoreSchema.fZscoreWfl: zWfl,
        FirestoreSchema.fNutritionalStatus: nutritionStatus,
        'updated_at': DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    await _invalidateCache(childId);
  }

  /// Helper untuk menyimpan data secara offline ke Hive cache dan Sync Queue
  Future<String> _saveOffline(
    String parentUid,
    String childId,
    String docId,
    GrowthDataModel record,
  ) async {
    final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId/${AppConstants.colGrowthRecords}/$docId';

    final op = SyncOperation(
      id: 'growth_$docId',
      type: SyncOperationType.createGrowthRecord,
      payload: {
        ...record.toMap(),
        FirestoreSchema.fCreatedAt: DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    final cachedHistory = await _cache.get<List<dynamic>>(
      CacheKeys.boxGrowthCache,
      CacheKeys.growthHistoryKey(childId),
    ) ?? [];

    final List<Map<String, dynamic>> updatedHistory = List.from(cachedHistory);
    updatedHistory.removeWhere((item) => item['id'] == docId || (item['child_id'] == childId && item['measuredAt'] == record.measuredAt.toIso8601String()));
    updatedHistory.add(record.copyWith(id: docId).toCacheMap());

    await _cache.set(
      CacheKeys.boxGrowthCache,
      CacheKeys.growthHistoryKey(childId),
      updatedHistory,
      ttl: CacheKeys.ttlOneHour,
    );

    await _cache.set(
      CacheKeys.boxGrowthCache,
      CacheKeys.latestGrowthKey(childId),
      record.copyWith(id: docId).toCacheMap(),
      ttl: CacheKeys.ttlOneHour,
    );

    return docId;
  }


  @override
  Future<GrowthDataModel?> getLatestRecord(
    String parentUid,
    String childId,
  ) async {
    final cached = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxGrowthCache,
      CacheKeys.latestGrowthKey(childId),
    );
    if (cached != null) {
      return _growthFromMap(cached);
    }

    try {
      final snap =
          await _growthCol(parentUid, childId)
              .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
              .limit(1)
              .get();

      if (snap.docs.isEmpty) return null;
      final model = GrowthDataModel.fromDoc(snap.docs.first);

      await _cache.set(
        CacheKeys.boxGrowthCache,
        CacheKeys.latestGrowthKey(childId),
        model.toCacheMap(),
        ttl: CacheKeys.ttlOneHour,
      );
      return model;
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil data pertumbuhan: ${e.message}');
    }
  }

  @override
  Future<List<GrowthDataModel>> getGrowthHistory(
    String parentUid,
    String childId,
  ) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxGrowthCache,
      CacheKeys.growthHistoryKey(childId),
    );
    if (cached != null) {
      return cached
          .cast<Map<String, dynamic>>()
          .map(_growthFromMap)
          .whereType<GrowthDataModel>()
          .toList();
    }

    try {
      final snap =
          await _growthCol(
            parentUid,
            childId,
          ).orderBy(FirestoreSchema.fMeasuredAt, descending: false).get();

      final records = snap.docs.map(GrowthDataModel.fromDoc).toList();

      await _cache.set(
        CacheKeys.boxGrowthCache,
        CacheKeys.growthHistoryKey(childId),
        records.map((r) => r.toCacheMap()).toList(),
        ttl: CacheKeys.ttlOneHour,
      );
      return records;
    } on FirebaseException catch (e) {
      throw NetworkException(
        'Gagal mengambil riwayat pertumbuhan: ${e.message}',
      );
    }
  }

  @override
  Stream<GrowthDataModel?> watchLatestRecord(String parentUid, String childId) {
    return _growthCol(parentUid, childId)
        .orderBy(FirestoreSchema.fMeasuredAt, descending: true)
        .limit(1)
        .snapshots()
        .map(
          (snap) =>
              snap.docs.isEmpty
                  ? null
                  : GrowthDataModel.fromDoc(snap.docs.first),
        );
  }

  @override
  Future<void> deleteRecord(
    String parentUid,
    String childId,
    String recordId,
  ) async {
    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      try {
        await _growthCol(parentUid, childId).doc(recordId).delete();
        await _invalidateCache(childId);
        return;
      } on FirebaseException catch (e) {
        throw NetworkException('Gagal menghapus data: ${e.message}');
      }
    }

    await _deleteOffline(parentUid, childId, recordId);
  }

  Future<void> _deleteOffline(
    String parentUid,
    String childId,
    String recordId,
  ) async {
    final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId/${AppConstants.colGrowthRecords}/$recordId';

    final op = SyncOperation(
      id: 'growth_delete_$recordId',
      type: SyncOperationType.deleteGrowthRecord,
      payload: {
        'child_id': childId,
        'record_id': recordId,
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    final cachedHistory = await _cache.get<List<dynamic>>(
      CacheKeys.boxGrowthCache,
      CacheKeys.growthHistoryKey(childId),
    ) ?? [];

    final List<Map<String, dynamic>> updatedHistory = List.from(cachedHistory);
    updatedHistory.removeWhere((item) => item['id'] == recordId);

    await _cache.set(
      CacheKeys.boxGrowthCache,
      CacheKeys.growthHistoryKey(childId),
      updatedHistory,
      ttl: CacheKeys.ttlOneHour,
    );

    final latestCache = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxGrowthCache,
      CacheKeys.latestGrowthKey(childId),
    );
    if (latestCache != null && latestCache['id'] == recordId) {
      await _cache.delete(CacheKeys.boxGrowthCache, CacheKeys.latestGrowthKey(childId));
    }
  }


  Future<GrowthDataModel> _enrichWithZScore(GrowthDataModel record) async {
    final zWfa = _zscore.calculateZScore(
      indicator: 'BB_per_U',
      gender: 'L',
      ageMonths: record.ageMonths,
      value: record.weightKg,
    );
    return GrowthDataModel(
      id: record.id,
      childId: record.childId,
      measuredAt: record.measuredAt,
      ageMonths: record.ageMonths,
      weightKg: record.weightKg,
      heightCm: record.heightCm,
      headCircCm: record.headCircCm,
      zscoreWfa: zWfa,
      nutritionalStatus:
          zWfa != null
              ? _mapStatusToString(_zscore.interpretWeightForAge(zWfa).status)
              : null,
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

  GrowthDataModel? _growthFromMap(Map<String, dynamic> map) {
    try {
      DateTime parseDate(dynamic val) {
        if (val is String) return DateTime.tryParse(val) ?? DateTime.now();
        if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
        if (val is Map) {
          final secs = (val['seconds'] as num?)?.toInt() ?? 0;
          return DateTime.fromMillisecondsSinceEpoch(secs * 1000);
        }
        return DateTime.now();
      }

      return GrowthDataModel(
        id: map['id'] as String? ?? '',
        childId: map['child_id'] as String? ?? map[FirestoreSchema.fChildId] as String? ?? '',
        measuredAt: parseDate(map[FirestoreSchema.fMeasuredAt]),
        ageMonths: (map[FirestoreSchema.fAgeMonths] as num?)?.toInt() ?? 0,
        weightKg: (map[FirestoreSchema.fWeightKg] as num?)?.toDouble() ?? 0,
        heightCm: (map[FirestoreSchema.fHeightCm] as num?)?.toDouble() ?? 0,
        headCircCm: (map[FirestoreSchema.fHeadCircCm] as num?)?.toDouble(),
        zscoreWfa: (map[FirestoreSchema.fZscoreWfa] as num?)?.toDouble(),
        zscoreLhfa: (map[FirestoreSchema.fZscoreLhfa] as num?)?.toDouble(),
        zscoreWfl: (map[FirestoreSchema.fZscoreWfl] as num?)?.toDouble(),
        nutritionalStatus: map[FirestoreSchema.fNutritionalStatus] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _invalidateCache(String childId) async {
    await Future.wait([
      _cache.delete(
        CacheKeys.boxGrowthCache,
        CacheKeys.latestGrowthKey(childId),
      ),
      _cache.delete(
        CacheKeys.boxGrowthCache,
        CacheKeys.growthHistoryKey(childId),
      ),
    ]);
  }
}
