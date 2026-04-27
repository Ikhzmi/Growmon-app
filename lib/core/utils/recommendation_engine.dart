import '../../../shared/models/kpsp_result_model.dart';
import 'recommendation_data.dart';

/// Engine yang menggenerate rekomendasi berdasarkan status gizi + hasil KPSP
/// Stateless — tidak perlu init atau cache, data dari recommendation_data.dart
class RecommendationEngine {
  RecommendationEngine._();

  /// Generate rekomendasi gabungan gizi + stimulasi
  ///
  /// [nutritionalStatus] — 'good' | 'under' | 'severe' | 'over' | 'obese'
  ///   (nilai dari GrowthDataModel.nutritionalStatus)
  /// [kpspInterpretation] — KpspInterpretation enum dari hasil KPSP terakhir
  /// [ageMonths] — usia anak dalam bulan saat ini
  static RecommendationResult generate({
    required String nutritionalStatus,
    required KpspInterpretation kpspInterpretation,
    required int ageMonths,
  }) {
    // Normalize nutritional status
    final normalizedStatus = _normalizeStatus(nutritionalStatus);

    // Ambil tips gizi
    final nutritionTips = NutritionRecommendationData.getByAge(
      ageMonths,
      normalizedStatus,
    );

    // Ambil tips stimulasi berdasarkan hasil KPSP
    final stimulationTips =
        StimulationRecommendationData.getByAgeAndInterpretation(
          ageMonths,
          kpspInterpretation.code,
        );

    // Urgency level — ambil yang paling tinggi antara gizi dan KPSP
    final gizUrgency = NutritionRecommendationData.getUrgencyLevel(
      normalizedStatus,
    );
    final kpspUrgency = _kpspUrgency(kpspInterpretation);
    final urgency = _maxUrgency(gizUrgency, kpspUrgency);

    // Summary
    final summary = _buildSummary(
      nutritionalStatus: normalizedStatus,
      kpspInterpretation: kpspInterpretation,
      ageMonths: ageMonths,
    );

    return RecommendationResult(
      ageMonths: ageMonths,
      nutritionTips: nutritionTips,
      stimulationTips: stimulationTips,
      summary: summary,
      urgencyLevel: urgency,
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────

  static String _normalizeStatus(String raw) {
    // Map dari berbagai kemungkinan value ke canonical form
    return switch (raw.toLowerCase()) {
      'good' || 'normal' || 'baik' => 'good',
      'under' || 'underweight' || 'kurang' => 'under',
      'severe' ||
      'severely_underweight' ||
      'severely_wasted' ||
      'buruk' => 'severe',
      'over' || 'overweight' || 'lebih' => 'over',
      'obese' || 'obesitas' => 'obese',
      _ => 'good',
    };
  }

  static String _kpspUrgency(KpspInterpretation interpretation) {
    return switch (interpretation) {
      KpspInterpretation.appropriate => 'normal',
      KpspInterpretation.doubtful => 'warning',
      KpspInterpretation.deviation => 'danger',
    };
  }

  static String _maxUrgency(String a, String b) {
    const order = ['normal', 'warning', 'danger'];
    final aIdx = order.indexOf(a);
    final bIdx = order.indexOf(b);
    return order[aIdx >= bIdx ? aIdx : bIdx];
  }

  static String _buildSummary({
    required String nutritionalStatus,
    required KpspInterpretation kpspInterpretation,
    required int ageMonths,
  }) {
    final giziLabel = switch (nutritionalStatus) {
      'good' => 'Gizi Baik',
      'under' => 'Berat Badan Kurang',
      'severe' => 'Gizi Buruk',
      'over' => 'Risiko Gizi Lebih',
      'obese' => 'Obesitas',
      _ => 'Gizi Baik',
    };

    final kpspLabel = kpspInterpretation.label;

    if (nutritionalStatus == 'severe' ||
        kpspInterpretation == KpspInterpretation.deviation) {
      return 'Status gizi: $giziLabel. Perkembangan: $kpspLabel. '
          'SEGERA konsultasikan ke tenaga kesehatan.';
    }

    if (nutritionalStatus != 'good' ||
        kpspInterpretation == KpspInterpretation.doubtful) {
      return 'Status gizi: $giziLabel. Perkembangan: $kpspLabel. '
          'Perlu perhatian dan stimulasi lebih intensif.';
    }

    return 'Status gizi: $giziLabel. Perkembangan: $kpspLabel. '
        'Teruskan pola asuh dan stimulasi yang baik!';
  }
}
