import '../../../shared/models/kpsp_result_model.dart';
import 'recommendation_data.dart';
import 'growmon_data_engine.dart';

/// Engine yang menggenerate rekomendasi berdasarkan status gizi + hasil KPSP
/// Sumber data utama: growmondata.json (Buku KIA 2024 + SDIDTK)
/// Fallback: recommendation_data.dart (data statis)
class RecommendationEngine {
  RecommendationEngine._();

  /// Generate rekomendasi gabungan gizi + stimulasi
  ///
  /// [nutritionalStatus] — 'good' | 'under' | 'severe' | 'over' | 'obese'
  ///   (nilai dari GrowthDataModel.nutritionalStatus)
  /// [kpspInterpretation] — KpspInterpretation enum dari hasil KPSP terakhir
  /// [ageMonths] — usia anak dalam bulan saat ini
  /// [zscoreWfl] — Z-Score BB/PB atau BB/TB, digunakan untuk panduan lebih tepat
  static RecommendationResult generate({
    required String nutritionalStatus,
    required KpspInterpretation kpspInterpretation,
    required int ageMonths,
    double? zscoreWfl,
  }) {
    final normalizedStatus = _normalizeStatus(nutritionalStatus);
    final engine = GrowmonDataEngine.instance;

    List<String> nutritionTips;
    if (engine.isInitialized) {
      GrowmonStatusGiziGuide? statusGuide;
      if (zscoreWfl != null) {
        statusGuide = engine.getStatusGuideFromZScore(zscoreWfl);
      } else {
        statusGuide = engine.getStatusGuide(normalizedStatus);
      }

      final nutritionEntry = engine.getNutritionForAge(ageMonths);

      nutritionTips = [];
      if (statusGuide != null && statusGuide.panduanMakan.isNotEmpty) {
        nutritionTips.addAll(statusGuide.panduanMakan);
      }
      if (nutritionEntry != null && nutritionTips.length < 5) {
        final extraTips = nutritionEntry.tips
            .where((t) => !nutritionTips.contains(t))
            .take(3);
        nutritionTips.addAll(extraTips);
      }
      if (statusGuide?.tindakLanjut != null &&
          statusGuide!.tindakLanjut!.isNotEmpty) {
        nutritionTips.add('⚠ ${statusGuide.tindakLanjut}');
      }
    } else {
      nutritionTips = NutritionRecommendationData.getByAge(
        ageMonths,
        normalizedStatus,
      );
    }

    List<String> stimulationTips;
    if (engine.isInitialized) {
      final stimEntry = engine.getStimulasiForAge(ageMonths);
      stimulationTips = stimEntry?.stimulasi.toList() ?? [];

      final kpspKey = switch (kpspInterpretation) {
        KpspInterpretation.appropriate => 'sesuai',
        KpspInterpretation.doubtful => 'meragukan',
        KpspInterpretation.deviation => 'penyimpangan',
      };
      final kpspIntervensi = engine.getKpspIntervensi(kpspKey);
      for (final tip in kpspIntervensi) {
        if (!stimulationTips.contains(tip)) {
          stimulationTips.add(tip);
        }
      }

      final statusGuide = engine.getStatusGuide(normalizedStatus);
      if (statusGuide != null &&
          statusGuide.stimulasiTambahan.isNotEmpty &&
          !stimulationTips.contains(statusGuide.stimulasiTambahan)) {
        stimulationTips.add(statusGuide.stimulasiTambahan);
      }
    } else {
      stimulationTips =
          StimulationRecommendationData.getByAgeAndInterpretation(
            ageMonths,
            kpspInterpretation.code,
          );
    }

    final giziUrgency = NutritionRecommendationData.getUrgencyLevel(
      normalizedStatus,
    );
    final kpspUrgency = _kpspUrgency(kpspInterpretation);
    final urgency = _maxUrgency(giziUrgency, kpspUrgency);

    final summary = _buildSummary(
      nutritionalStatus: normalizedStatus,
      kpspInterpretation: kpspInterpretation,
      ageMonths: ageMonths,
    );

    return RecommendationResult(
      ageMonths: ageMonths,
      nutritionTips: nutritionTips.isEmpty
          ? ['Lanjutkan pola makan bergizi sesuai usia anak.']
          : nutritionTips,
      stimulationTips: stimulationTips.isEmpty
          ? ['Stimulasi anak sesuai tahapan usianya.']
          : stimulationTips,
      summary: summary,
      urgencyLevel: urgency,
    );
  }


  static String _normalizeStatus(String raw) {
    return switch (raw.toLowerCase()) {
      'good' || 'normal' || 'baik' => 'good',
      'under' || 'underweight' || 'kurang' => 'under',
      'severe' ||
      'severely_underweight' ||
      'severely_wasted' ||
      'buruk' => 'severe',
      'over' || 'overweight' || 'lebih' || 'risk' || 'possible_overweight' || 'possibleoverweight' || 'berisiko gizi lebih' => 'over',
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
