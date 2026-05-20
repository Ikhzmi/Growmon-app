import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../../core/cache/cache_keys.dart';
import '../../../core/cache/hive_cache_service.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/firebase/firebase_service.dart';
import '../../../core/firebase/firestore_schema.dart';
import '../../../core/network/rate_limiter.dart';
import '../../../core/utils/kpsp_engine.dart';
import '../../../shared/models/kpsp_result_model.dart';
import '../domain/kpsp_repository.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/connectivity_service.dart';
import '../../../core/sync/sync_queue.dart';


/// Implementasi KpspRepository — offline-first dengan Hive cache
class KpspRepositoryImpl implements KpspRepository {
  KpspRepositoryImpl()
    : _db = FirebaseService.instance.firestore,
      _cache = HiveCacheService.instance,
      _limiter = RateLimiter();

  final FirebaseFirestore _db;
  final HiveCacheService _cache;
  final RateLimiter _limiter;

  CollectionReference<Map<String, dynamic>> _kpspCol(
    String parentUid,
    String childId,
  ) => _db
      .collection(FirestoreSchema.users)
      .doc(parentUid)
      .collection(FirestoreSchema.children)
      .doc(childId)
      .collection(FirestoreSchema.kpspResults);

  // ─── Questions (sync from in-memory engine) ──────────────────

  @override
  List<KpspQuestion> getQuestions(int ageMonths) {
    return KpspEngine.instance.getQuestions(ageMonths);
  }

  // ─── Save ─────────────────────────────────────────────────────

  @override
  Future<String> saveResult({
    required String parentUid,
    required KpspResultModel result,
  }) async {
    final isOnline = ConnectivityService.instance.currentStatus;

    if (isOnline) {
      if (!_limiter.allow(RateLimitKeys.saveKpspResult)) {
        throw NetworkException('Terlalu banyak permintaan. Tunggu sebentar.');
      }

      try {
        final docRef = _kpspCol(parentUid, result.childId).doc();

        final data = {
          ...result.toMap(),
          FirestoreSchema.fCreatedAt: FieldValue.serverTimestamp(),
        };

        debugPrint('🔵 KPSP Save - Parent: $parentUid, Child: ${result.childId}');
        debugPrint('🔵 KPSP Save - Data: $data');

        await docRef.set(data);

        debugPrint('✅ KPSP Save - Success! Doc ID: ${docRef.id}');

        await _invalidateCache(result.childId);

        return docRef.id;
      } on FirebaseException catch (e) {
        debugPrint('❌ KPSP Save - Firebase Error: ${e.code} - ${e.message}');
        // Fallback ke penyimpanan offline jika gagal koneksi
      } catch (e) {
        debugPrint('❌ KPSP Save - Error: $e');
        // Fallback ke penyimpanan offline jika gagal koneksi
      }
    }

    // Penyimpanan offline
    final docId = result.id.isNotEmpty
        ? result.id
        : _db.collection(AppConstants.colUsers).doc(parentUid).collection(AppConstants.colChildren).doc(result.childId).collection(AppConstants.colKpspResults).doc().id;

    final resultWithId = result.copyWith(id: docId);

    await _saveKpspOffline(parentUid, resultWithId, docId);
    return docId;
  }

  /// Helper untuk menyimpan hasil KPSP secara offline ke Hive cache dan Sync Queue
  Future<void> _saveKpspOffline(
    String parentUid,
    KpspResultModel result,
    String docId,
  ) async {
    final path = '${AppConstants.colUsers}/$parentUid/${AppConstants.colChildren}/${result.childId}/${AppConstants.colKpspResults}/$docId';

    final op = SyncOperation(
      id: 'kpsp_$docId',
      type: SyncOperationType.createKpspResult,
      payload: {
        ...result.toMap(),
        FirestoreSchema.fCreatedAt: DateTime.now().toIso8601String(),
      },
      path: path,
      createdAt: DateTime.now(),
    );
    await SyncQueue.instance.enqueue(op);

    // Update Cache Data Terbaru
    await _cache.set(
      CacheKeys.boxKpspData,
      CacheKeys.kpspResultKey(result.childId),
      result.toCacheMap(),
      ttl: CacheKeys.ttlOneHour,
    );

    // Update Cache Riwayat
    final cachedHistory = await _cache.get<List<dynamic>>(
      CacheKeys.boxKpspData,
      '${CacheKeys.kpspResultKey(result.childId)}_history',
    ) ?? [];

    final List<Map<String, dynamic>> updatedHistory = List.from(cachedHistory);
    updatedHistory.removeWhere((item) => item['id'] == docId);
    updatedHistory.add(result.toCacheMap());

    await _cache.set(
      CacheKeys.boxKpspData,
      '${CacheKeys.kpspResultKey(result.childId)}_history',
      updatedHistory,
      ttl: CacheKeys.ttlOneHour,
    );
  }

  // ─── Read ──────────────────────────────────────────────────────

  @override
  Future<KpspResultModel?> getLatestResult({
    required String parentUid,
    required String childId,
  }) async {
    final cached = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxKpspData,
      CacheKeys.kpspResultKey(childId),
    );
    if (cached != null) {
      return _resultFromMap(cached);
    }

    try {
      final snap =
          await _kpspCol(parentUid, childId)
              .orderBy(FirestoreSchema.fEvaluatedAt, descending: true)
              .limit(1)
              .get();

      if (snap.docs.isEmpty) return null;

      final model = KpspResultModel.fromDoc(snap.docs.first);

      await _cache.set(
        CacheKeys.boxKpspData,
        CacheKeys.kpspResultKey(childId),
        model.toCacheMap(),
        ttl: CacheKeys.ttlOneHour,
      );
      return model;
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil hasil KPSP: ${e.message}');
    }
  }

  @override
  Future<List<KpspResultModel>> getResultHistory({
    required String parentUid,
    required String childId,
  }) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxKpspData,
      '${CacheKeys.kpspResultKey(childId)}_history',
    );
    if (cached != null) {
      return cached
          .cast<Map<String, dynamic>>()
          .map(_resultFromMap)
          .whereType<KpspResultModel>()
          .toList();
    }

    try {
      final snap =
          await _kpspCol(
            parentUid,
            childId,
          ).orderBy(FirestoreSchema.fEvaluatedAt, descending: false).get();

      final results = snap.docs.map(KpspResultModel.fromDoc).toList();

      await _cache.set(
        CacheKeys.boxKpspData,
        '${CacheKeys.kpspResultKey(childId)}_history',
        results.map((r) => r.toCacheMap()).toList(),
        ttl: CacheKeys.ttlOneHour,
      );
      return results;
    } on FirebaseException catch (e) {
      throw NetworkException('Gagal mengambil riwayat KPSP: ${e.message}');
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────

  KpspResultModel? _resultFromMap(Map<String, dynamic> map) {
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

      final score = (map[FirestoreSchema.fScore] as num?)?.toInt() ?? 0;
      final interpreStr =
          map[FirestoreSchema.fInterpretation] as String? ?? 'deviation';
      final interpretation = KpspInterpretation.values.firstWhere(
        (e) => e.code == interpreStr,
        orElse: () => KpspInterpretation.deviation,
      );
      final rawAnswers = Map<String, dynamic>.from(
        map[FirestoreSchema.fAnswers] as Map? ?? {},
      );

      return KpspResultModel(
        id: map['id'] as String? ?? '',
        childId:
            map['child_id'] as String? ??
            map[FirestoreSchema.fChildId] as String? ??
            '',
        evaluatedAt: parseDate(map[FirestoreSchema.fEvaluatedAt]),
        ageGroup: (map[FirestoreSchema.fAgeGroup] as num?)?.toInt() ?? 6,
        answers: rawAnswers.map((k, v) => MapEntry(k, v as bool)),
        score: score,
        interpretation: interpretation,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _invalidateCache(String childId) async {
    await Future.wait([
      _cache.delete(CacheKeys.boxKpspData, CacheKeys.kpspResultKey(childId)),
      _cache.delete(
        CacheKeys.boxKpspData,
        '${CacheKeys.kpspResultKey(childId)}_history',
      ),
    ]);
  }
}
