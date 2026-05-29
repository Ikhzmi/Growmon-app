import '../../../../core/utils/recommendation_data.dart';
import '../../../../shared/models/kpsp_result_model.dart';

/// Interface RecommendationRepository
abstract class RecommendationRepository {
  /// Generate rekomendasi gabungan gizi + stimulasi untuk satu anak
  Future<RecommendationResult> getRecommendation({
    required String childId,
    required String nutritionalStatus,
    required KpspInterpretation kpspInterpretation,
    required int ageMonths,
    double? zscoreWfl,
  });
}

