import '../../../../core/cache/cache_keys.dart';
import '../../../../core/cache/hive_cache_service.dart';
import '../../../../core/utils/recommendation_data.dart';
import '../../../../core/utils/recommendation_engine.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../domain/recommendation_repository.dart';

/// Implementasi RecommendationRepository
/// Tidak menggunakan Firestore — rekomendasi di-generate lokal via RecommendationEngine
/// Cache ke Hive (growth_cache) dengan TTL 1 jam
class RecommendationRepositoryImpl implements RecommendationRepository {
  RecommendationRepositoryImpl() : _cache = HiveCacheService.instance;

  final HiveCacheService _cache;

  @override
  Future<RecommendationResult> getRecommendation({
    required String childId,
    required String nutritionalStatus,
    required KpspInterpretation kpspInterpretation,
    required int ageMonths,
  }) async {
    // Buat cache key unik berdasarkan input parameter
    final cacheKey =
        '${CacheKeys.recommendationKey(childId)}'
        '_${nutritionalStatus}_${kpspInterpretation.code}_$ageMonths';

    // Cek cache dulu
    final cached = await _cache.get<Map<String, dynamic>>(
      CacheKeys.boxGrowthCache,
      cacheKey,
    );
    if (cached != null) {
      return RecommendationResult.fromMap(cached);
    }

    // Generate baru
    final result = RecommendationEngine.generate(
      nutritionalStatus: nutritionalStatus,
      kpspInterpretation: kpspInterpretation,
      ageMonths: ageMonths,
    );

    // Cache 1 jam
    await _cache.set(
      CacheKeys.boxGrowthCache,
      cacheKey,
      result.toMap(),
      ttl: CacheKeys.ttlOneHour,
    );

    return result;
  }
}
