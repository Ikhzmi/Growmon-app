import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/recommendation_data.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../../data/recommendation_repository_impl.dart';
import '../../domain/recommendation_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../../kpsp/presentation/providers/kpsp_provider.dart';

// ─── Repository Provider ─────────────────────────────────────

final recommendationRepositoryProvider = Provider<RecommendationRepository>((
  ref,
) {
  return RecommendationRepositoryImpl();
});

// ─── Recommendation Provider ──────────────────────────────────
/// ✅ Siap (Sprint 3)
/// Dev B: watch ini untuk mendapatkan rekomendasi gabungan gizi + KPSP
///
/// Cara pakai:
/// ```dart
/// final rec = ref.watch(recommendationProvider(childId));
/// rec.when(
///   data: (result) => result != null
///     ? Text(result.summary)
///     : Text('Belum ada data'),
///   loading: () => CircularProgressIndicator(),
///   error: (e, _) => Text('Error: $e'),
/// );
/// ```
final recommendationProvider = FutureProvider.autoDispose.family<
  RecommendationResult?,
  String
>((ref, childId) async {
  final authState = ref.watch(authStateProvider);
  final user = authState.valueOrNull;
  if (user == null) return null;

  // Ambil data growth terbaru (untuk status gizi + usia)
  final latestGrowth = ref.watch(latestGrowthProvider(childId)).valueOrNull;
  if (latestGrowth == null) return null;

  // Ambil hasil KPSP terakhir (opsional — jika belum ada, default 'appropriate')
  final kpspResult = await ref.watch(kpspResultProvider(childId).future);
  final kpspInterpretation =
      kpspResult?.interpretation ?? KpspInterpretation.appropriate;

  final nutritionalStatus = latestGrowth.nutritionalStatus ?? 'good';
  final ageMonths = latestGrowth.ageMonths;

  return ref
      .read(recommendationRepositoryProvider)
      .getRecommendation(
        childId: childId,
        nutritionalStatus: nutritionalStatus,
        kpspInterpretation: kpspInterpretation,
        ageMonths: ageMonths,
        zscoreWfa: latestGrowth.zscoreWfa, // ✅ Z-Score presisi dari pengukuran
      );
});
