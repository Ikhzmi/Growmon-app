import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/network/rate_limiter.dart';
import '../../../core/utils/date_utils.dart';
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
  Future<String> saveGrowthRecord(GrowthDataModel record, {required String gender}) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    final enriched = await _enrichWithZScore(record, gender: gender);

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
    required DateTime measuredAt,
  }) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    // Hitung ageMonths berdasarkan tanggal pengukuran
    final ageMonths = AppDateUtils.calculateAgeMonths(
      child.birthDate,
      reference: measuredAt,
    );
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
        zWfl != null
            ? _mapStatusToString(_zscore.interpretWeightForHeight(zWfl).status)
            : null;

    final record = GrowthDataModel(
      id: '',
      childId: child.id,
      measuredAt: measuredAt,
      ageMonths: ageMonths,
      weightKg: weightKg,
      heightCm: heightCm,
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
    int? ageMonths,
    required String gender,
    DateTime? measuredAt,
    DateTime? childBirthDate,
  }) async {
    if (!_limiter.allow(RateLimitKeys.saveGrowthRecord)) {
      throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
    }

    int useAgeMonths;
    final useGender = gender;

    // Hitung ulang ageMonths berdasarkan measuredAt dan birthDate jika tersedia
    if (measuredAt != null && childBirthDate != null) {
      useAgeMonths = AppDateUtils.calculateAgeMonths(childBirthDate, reference: measuredAt);
    } else if (ageMonths != null) {
      useAgeMonths = ageMonths;
    } else {
      // Fallback ke existing record untuk ageMonths
      int existingAgeMonths = 0;
      DateTime? existingMeasuredAt;
      final existing = await _growthCol(parentUid, childId).doc(recordId).get();
      if (existing.exists) {
        final data = existing.data();
        existingAgeMonths = (data?[FirestoreSchema.fAgeMonths] as num?)?.toInt() ?? 0;
        final rawMeasured = data?[FirestoreSchema.fMeasuredAt];
        existingMeasuredAt = rawMeasured is Timestamp
            ? rawMeasured.toDate()
            : (rawMeasured is String && rawMeasured.isNotEmpty ? DateTime.tryParse(rawMeasured) : null);
      }

      // Jika measuredAt berubah, hitung ageMonths dari perubahan tanggal
      if (measuredAt != null && existingMeasuredAt != null) {
        // Hitung perubahan bulan dari perubahan tanggal
        final monthDiff = measuredAt.difference(existingMeasuredAt).inDays / 30;
        useAgeMonths = (existingAgeMonths + monthDiff).round();
      } else if (existing.exists) {
        useAgeMonths = existingAgeMonths;
      } else {
        useAgeMonths = 0;
      }
    }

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
        zWfl != null
            ? _mapStatusToString(_zscore.interpretWeightForHeight(zWfl).status)
            : null;

    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      try {
        final updateData = <String, dynamic>{
          FirestoreSchema.fWeightKg: weightKg,
          FirestoreSchema.fHeightCm: heightCm,
          FirestoreSchema.fZscoreWfa: zWfa,
          FirestoreSchema.fZscoreLhfa: zLhfa,
          FirestoreSchema.fZscoreWfl: zWfl,
          FirestoreSchema.fNutritionalStatus: nutritionStatus,
          'updated_at': FieldValue.serverTimestamp(),
        };
        if (measuredAt != null) {
          updateData[FirestoreSchema.fMeasuredAt] = measuredAt;
        }
        await _growthCol(parentUid, childId).doc(recordId).update(updateData);

        await _invalidateCache(childId);
        return true;
      } catch (e) {
      }
    }

    await _updateOffline(parentUid, childId, recordId, weightKg, heightCm, zWfa, zLhfa, zWfl, nutritionStatus, measuredAt: measuredAt);
    return true;
  }

  Future<void> _updateOffline(
    String parentUid,
    String childId,
    String recordId,
    double weightKg,
    double heightCm,
    double? zWfa,
    double? zLhfa,
    double? zWfl,
    String? nutritionStatus, {
    DateTime? measuredAt,
  }) async {
    try {
      final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId/${AppConstants.colGrowthRecords}/$recordId';

      final payload = <String, dynamic>{
        'child_id': childId,
        'record_id': recordId,
        FirestoreSchema.fWeightKg: weightKg,
        FirestoreSchema.fHeightCm: heightCm,
        FirestoreSchema.fZscoreWfa: zWfa,
        FirestoreSchema.fZscoreLhfa: zLhfa,
        FirestoreSchema.fZscoreWfl: zWfl,
        FirestoreSchema.fNutritionalStatus: nutritionStatus,
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (measuredAt != null) {
        payload[FirestoreSchema.fMeasuredAt] = measuredAt;
      }

      final op = SyncOperation(
        id: 'growth_update_$recordId',
        type: SyncOperationType.updateGrowthRecord,
        payload: payload,
        path: path,
        createdAt: DateTime.now(),
      );

      try {
        await SyncQueue.instance.enqueue(op);
      } catch (e) {
        debugPrint('Gagal simpan update ke sync queue: $e');
      }

      try {
        await _invalidateCache(childId);
      } catch (e) {
        debugPrint('Gagal invalidate cache: $e');
      }
    } catch (e) {
      debugPrint('Error di _updateOffline: $e');
    }
  }

  /// Helper untuk menyimpan data secara offline ke Hive cache dan Sync Queue
  Future<String> _saveOffline(
    String parentUid,
    String childId,
    String docId,
    GrowthDataModel record,
  ) async {
    try {
      final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/$childId/${AppConstants.colGrowthRecords}/$docId';

      // Buat payload dengan field yang sesuai untuk Firestore
      // Gunakan Timestamp untuk createdAt agar valid di Firestore
      final payload = <String, dynamic>{
        FirestoreSchema.fChildId: record.childId,
        FirestoreSchema.fMeasuredAt: Timestamp.fromDate(record.measuredAt),
        FirestoreSchema.fAgeMonths: record.ageMonths,
        FirestoreSchema.fWeightKg: record.weightKg,
        FirestoreSchema.fHeightCm: record.heightCm,
        if (record.zscoreWfa != null) FirestoreSchema.fZscoreWfa: record.zscoreWfa,
        if (record.zscoreLhfa != null) FirestoreSchema.fZscoreLhfa: record.zscoreLhfa,
        if (record.zscoreWfl != null) FirestoreSchema.fZscoreWfl: record.zscoreWfl,
        if (record.nutritionalStatus != null)
          FirestoreSchema.fNutritionalStatus: record.nutritionalStatus,
        FirestoreSchema.fCreatedAt: Timestamp.now(), // Gunakan Timestamp untuk validitas Firestore
      };

      final op = SyncOperation(
        id: 'growth_$docId',
        type: SyncOperationType.createGrowthRecord,
        payload: payload,
        path: path,
        createdAt: DateTime.now(),
      );

      // Simpan ke sync queue (untuk sync saat online)
      try {
        await SyncQueue.instance.enqueue(op);
      } catch (e) {
        debugPrint('Gagal simpan ke sync queue: $e');
      }

      // Simpan ke cache lokal
      try {
        final cachedHistory = await _cache.get<List<dynamic>>(
          CacheKeys.boxGrowthCache,
          CacheKeys.growthHistoryKey(childId),
        ) ?? [];

        final List<Map<String, dynamic>> updatedHistory = List.from(cachedHistory);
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
      } catch (e) {
        debugPrint('Gagal simpan ke cache: $e');
        // Lanjutkan meskipun cache gagal - data sudah di queue
      }

      return docId;
    } catch (e) {
      // Fallback: kembalikan docId agar UI tidak error
      debugPrint('Error di _saveOffline: $e');
      return docId;
    }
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
              .limit(5)
              .get();

      if (snap.docs.isEmpty) return null;
      
      final models = snap.docs.map(GrowthDataModel.fromDoc).toList();
      models.sort((a, b) {
        final dateComp = b.measuredAt.compareTo(a.measuredAt);
        if (dateComp != 0) return dateComp;
        return b.id.compareTo(a.id);
      });
      final model = models.first;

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
      records.sort((a, b) {
        final dateComp = a.measuredAt.compareTo(b.measuredAt);
        if (dateComp != 0) return dateComp;
        return a.id.compareTo(b.id);
      });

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
        .limit(5)
        .snapshots()
        .map((snap) {
          if (snap.docs.isEmpty) return null;
          final models = snap.docs.map(GrowthDataModel.fromDoc).toList();
          models.sort((a, b) {
            final dateComp = b.measuredAt.compareTo(a.measuredAt);
            if (dateComp != 0) return dateComp;
            return b.id.compareTo(a.id);
          });
          return models.first;
        });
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

  @override
  Future<void> recalculateAllRecordsForChild(
    String parentUid,
    dynamic child,
  ) async {
    try {
      final childId = child.id as String;
      final gender = child.gender as String;
      final birthDate = child.birthDate as DateTime;

      final snap = await _growthCol(parentUid, childId).get();
      if (snap.docs.isEmpty) {
        await _invalidateCache(childId);
        return;
      }

      final batch = FirebaseService.instance.firestore.batch();
      final updatedModels = <GrowthDataModel>[];

      for (final doc in snap.docs) {
        final record = GrowthDataModel.fromDoc(doc);
        final ageMonths = AppDateUtils.calculateAgeMonths(
          birthDate,
          reference: record.measuredAt,
        );

        final zWfa = _zscore.calculateZScore(
          indicator: 'BB_per_U',
          gender: gender,
          ageMonths: ageMonths,
          value: record.weightKg,
        );
        final zLhfa = _zscore.calculateZScore(
          indicator: 'PB_per_U',
          gender: gender,
          ageMonths: ageMonths,
          value: record.heightCm,
        );
        final zWfl = _zscore.calculateZScoreWeightForHeight(
          gender: gender,
          weightKg: record.weightKg,
          heightCm: record.heightCm,
        );
        final nutritionStatus = zWfl != null
            ? _mapStatusToString(_zscore.interpretWeightForHeight(zWfl).status)
            : null;

        final updatedMap = {
          'ageMonths': ageMonths,
          'zscoreWfa': zWfa,
          'zscoreLhfa': zLhfa,
          'zscoreWfl': zWfl,
          'nutritionalStatus': nutritionStatus,
        };

        batch.update(doc.reference, updatedMap);

        updatedModels.add(
          record.copyWith(
            ageMonths: ageMonths,
            zscoreWfa: zWfa,
            zscoreLhfa: zLhfa,
            zscoreWfl: zWfl,
            nutritionalStatus: nutritionStatus,
          ),
        );
      }

      await batch.commit();

      // Update local cache dengan data yang sudah dihitung ulang
      await _invalidateCache(childId);
      if (updatedModels.isNotEmpty) {
        updatedModels.sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
        await _cache.set(
          CacheKeys.boxGrowthCache,
          CacheKeys.latestGrowthKey(childId),
          updatedModels.first.toCacheMap(),
          ttl: CacheKeys.ttlOneHour,
        );
        final ascModels = List<GrowthDataModel>.from(updatedModels)
          ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
        await _cache.set(
          CacheKeys.boxGrowthCache,
          CacheKeys.growthHistoryKey(childId),
          ascModels.map((r) => r.toCacheMap()).toList(),
          ttl: CacheKeys.ttlOneHour,
        );
      }
    } catch (e) {
      debugPrint('Error recalculating records for child: $e');
    }
  }


  Future<GrowthDataModel> _enrichWithZScore(GrowthDataModel record, {required String gender}) async {
    final zWfa = _zscore.calculateZScore(
      indicator: 'BB_per_U',
      gender: gender,
      ageMonths: record.ageMonths,
      value: record.weightKg,
    );
    final zLhfa = _zscore.calculateZScore(
      indicator: 'PB_per_U',
      gender: gender,
      ageMonths: record.ageMonths,
      value: record.heightCm,
    );
    final zWfl = _zscore.calculateZScoreWeightForHeight(
      gender: gender,
      weightKg: record.weightKg,
      heightCm: record.heightCm,
    );
    return GrowthDataModel(
      id: record.id,
      childId: record.childId,
      measuredAt: record.measuredAt,
      ageMonths: record.ageMonths,
      weightKg: record.weightKg,
      heightCm: record.heightCm,
      zscoreWfa: zWfa,
      zscoreLhfa: zLhfa,
      zscoreWfl: zWfl,
      nutritionalStatus:
          zWfl != null
              ? _mapStatusToString(_zscore.interpretWeightForHeight(zWfl).status)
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
    try {
      await Future.wait([
        _cache.delete(
          CacheKeys.boxGrowthCache,
          CacheKeys.latestGrowthKey(childId),
        ),
        _cache.delete(
          CacheKeys.boxGrowthCache,
          CacheKeys.growthHistoryKey(childId),
        ),
        _cache.delete(
          CacheKeys.boxGrowthCache,
          CacheKeys.dashboardKey(childId),
        ),
        _cache.delete(
          CacheKeys.boxAdminDashboard,
          CacheKeys.dashboardKey(childId),
        ),
      ]);
    } catch (e) {
      debugPrint('Error invalidate cache: $e');
    }
  }
}
