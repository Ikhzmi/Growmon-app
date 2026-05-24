import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/growth_data_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../data/growth_repository_impl.dart';
import '../../domain/growth_repository.dart';


final growthRepositoryProvider = Provider<GrowthRepository>((ref) {
  return GrowthRepositoryImpl();
});

/// ✅ Siap Sprint 2
/// Dev B: ref.watch(latestGrowthProvider(childId)) di home dashboard card
final latestGrowthProvider = StreamProvider.autoDispose
    .family<GrowthDataModel?, String>((ref, childId) {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid;
      if (uid == null) return const Stream.empty();

      final repo = ref.watch(growthRepositoryProvider);
      return repo.watchLatestRecord(uid, childId);
    });

/// ✅ Siap Sprint 2
/// Dev B: ref.watch(growthHistoryProvider(childId)) untuk data fl_chart
final growthHistoryProvider = FutureProvider.autoDispose
    .family<List<GrowthDataModel>, String>((ref, childId) async {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid;
      if (uid == null) return [];
      return ref.watch(growthRepositoryProvider).getGrowthHistory(uid, childId);
    });

/// ✅ Siap Sprint 2
/// Dev B: ref.watch(normalRangeProvider((ageMonths: 12, gender: 'L')))
/// Returns map dengan minWeight, maxWeight, minHeight, maxHeight
final normalRangeProvider =
    Provider.family<NormalRange?, ({int ageMonths, String gender})>((
      ref,
      params,
    ) {
      return ZScoreCalculator.instance.getNormalRange(
        params.ageMonths,
        params.gender,
      );
    });

/// ✅ Siap Sprint 2
/// Dev B: gunakan saat menampilkan interpretasi hasil pengukuran
final zScoreInterpretProvider =
    Provider.family<ZScoreResult?, ({double zScore, String type})>((
      ref,
      params,
    ) {
      final calc = ZScoreCalculator.instance;
      return switch (params.type) {
        'wfa' => calc.interpretWeightForAge(params.zScore),
        'lhfa' => calc.interpretHeightForAge(params.zScore),
        'wfl' => calc.interpretWeightForHeight(params.zScore),
        _ => null,
      };
    });


class GrowthNotifier extends StateNotifier<AsyncValue<void>> {
  GrowthNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  final GrowthRepository _repo;
  final Ref _ref;

  /// Simpan data pengukuran baru dengan Z-Score otomatis
  /// [child] diperlukan untuk gender + usia → akurasi Z-Score
  Future<String?> saveRecord({
    required String parentUid,
    required ChildModel child,
    required double weightKg,
    required double heightCm,
    double? headCircCm,
  }) async {
    state = const AsyncValue.loading();
    try {
      final impl = _repo as GrowthRepositoryImpl;
      final docId = await impl.saveRecord(
        parentUid: parentUid,
        child: child,
        weightKg: weightKg,
        heightCm: heightCm,
        headCircCm: headCircCm,
      );
      state = const AsyncValue.data(null);

      _ref.invalidate(growthHistoryProvider(child.id));
      _ref.invalidate(latestGrowthProvider(child.id));
      _ref.invalidate(dashboardSummaryProvider(child.id));

      return docId;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return null;
    } catch (e) {
      state = AsyncValue.error(
        NetworkException('Gagal menyimpan. Coba lagi.'),
        StackTrace.current,
      );
      return null;
    }
  }

  /// Hapus record
  Future<bool> deleteRecord({
    required String parentUid,
    required String childId,
    required String recordId,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.deleteRecord(parentUid, childId, recordId);
      state = const AsyncValue.data(null);

      _ref.invalidate(growthHistoryProvider(childId));
      _ref.invalidate(latestGrowthProvider(childId));
      _ref.invalidate(dashboardSummaryProvider(childId));

      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  /// Update record pertumbuhan yang sudah ada
  Future<bool> updateRecord({
    required String parentUid,
    required String childId,
    required String recordId,
    required double weightKg,
    required double heightCm,
    double? headCircCm,
  }) async {
    state = const AsyncValue.loading();
    try {
      final impl = _repo as GrowthRepositoryImpl;
      await impl.updateRecord(
        parentUid: parentUid,
        childId: childId,
        recordId: recordId,
        weightKg: weightKg,
        heightCm: heightCm,
        headCircCm: headCircCm,
      );
      state = const AsyncValue.data(null);

      _ref.invalidate(growthHistoryProvider(childId));
      _ref.invalidate(latestGrowthProvider(childId));
      _ref.invalidate(dashboardSummaryProvider(childId));

      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(
        NetworkException('Gagal memperbarui. Coba lagi.'),
        StackTrace.current,
      );
      return false;
    }
  }
}

final growthNotifierProvider =
    StateNotifierProvider<GrowthNotifier, AsyncValue<void>>((ref) {
      return GrowthNotifier(ref.watch(growthRepositoryProvider), ref);
    });

/// ✅ Siap Sprint 2
/// Dev B: watch ini di home screen untuk summary status anak aktif
final dashboardSummaryProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, childId) async {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid;
      if (uid == null) return null;

      final children = await ref.watch(childrenProvider.future);
      ChildModel? child;
      for (final c in children) {
        if (c.id == childId) {
          child = c;
          break;
        }
      }
      if (child == null) {
        child = await ref.read(childDetailProvider(childId).future);
      }
      if (child == null) return null;

      final latest = await ref
          .read(growthRepositoryProvider)
          .getLatestRecord(uid, childId);

      if (latest == null) {
        return {
          'child': child,
          'hasRecord': false,
          'ageMonths': child.ageMonths,
          'ageLabel': child.ageLabel,
        };
      }

      final normalRange = ZScoreCalculator.instance.getNormalRange(
        child.ageMonths,
        child.gender,
      );

      return {
        'child': child,
        'hasRecord': true,
        'latest': latest,
        'ageMonths': child.ageMonths,
        'ageLabel': child.ageLabel,
        'normalRange': normalRange,
        'weightStatus':
            latest.zscoreWfa != null
                ? ZScoreCalculator.instance
                    .interpretWeightForAge(latest.zscoreWfa!)
                    .statusLabel
                : 'Belum ada data',
        'heightStatus':
            latest.zscoreLhfa != null
                ? ZScoreCalculator.instance
                    .interpretHeightForAge(latest.zscoreLhfa!)
                    .statusLabel
                : 'Belum ada data',
      };
    });
