import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/zscore_calculator.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/growth_data_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../data/growth_repository_impl.dart';
import '../../domain/growth_repository.dart';

final growthRepositoryProvider = Provider<GrowthRepository>((ref) {
  return GrowthRepositoryImpl();
});

final latestGrowthProvider = StreamProvider.autoDispose
    .family<GrowthDataModel?, String>((ref, childId) {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid;
      if (uid == null) return const Stream.empty();

      final repo = ref.watch(growthRepositoryProvider);
      return repo.watchLatestRecord(uid, childId);
    });

final growthHistoryProvider = FutureProvider.autoDispose
    .family<List<GrowthDataModel>, String>((ref, childId) async {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid;
      if (uid == null) return [];
      return ref.watch(growthRepositoryProvider).getGrowthHistory(uid, childId);
    });

/// Returns map dengan minWeight, maxWeight, minHeight, maxHeight
final normalRangeProvider = Provider.family<
  NormalRange?,
  ({int ageMonths, String gender})
>((ref, params) {
  final clean = params.gender.trim().toLowerCase();
  final normalized = (clean.startsWith('l') || clean == 'male') ? 'L' : 'P';
  return ZScoreCalculator.instance.getNormalRange(params.ageMonths, normalized);
});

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
    required DateTime measuredAt,
  }) async {
    state = const AsyncValue.loading();
    try {
      final impl = _repo as GrowthRepositoryImpl;

      // Ambil record terakhir sebelum menyimpan record baru
      final prevRecord = await impl.getLatestRecord(parentUid, child.id);

      final docId = await impl.saveRecord(
        parentUid: parentUid,
        child: child,
        weightKg: weightKg,
        heightCm: heightCm,
        measuredAt: measuredAt,
      );
      state = const AsyncValue.data(null);

      _ref.invalidate(growthHistoryProvider(child.id));
      _ref.invalidate(latestGrowthProvider(child.id));
      _ref.invalidate(dashboardSummaryProvider(child.id));

      // Ambil record yang baru saja disimpan untuk mendapatkan zscore lengkapnya
      final newRecord = await impl.getLatestRecord(parentUid, child.id);
      if (newRecord != null) {
        unawaited(
          _triggerCelebratoryAndRecommendation(
            child.name,
            prevRecord,
            newRecord,
          ),
        );
      }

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

  Future<void> _triggerCelebratoryAndRecommendation(
    String childName,
    GrowthDataModel? prevRecord,
    GrowthDataModel newRecord,
  ) async {
    final calc = ZScoreCalculator.instance;
    final wfa =
        newRecord.zscoreWfa != null
            ? calc.interpretWeightForAge(newRecord.zscoreWfa!)
            : null;
    final lhfa =
        newRecord.zscoreLhfa != null
            ? calc.interpretHeightForAge(newRecord.zscoreLhfa!)
            : null;
    final wfl =
        newRecord.zscoreWfl != null
            ? calc.interpretWeightForHeight(newRecord.zscoreWfl!)
            : null;

    final prevWfa =
        prevRecord?.zscoreWfa != null
            ? calc.interpretWeightForAge(prevRecord!.zscoreWfa!)
            : null;
    final prevLhfa =
        prevRecord?.zscoreLhfa != null
            ? calc.interpretHeightForAge(prevRecord!.zscoreLhfa!)
            : null;
    final prevWfl =
        prevRecord?.zscoreWfl != null
            ? calc.interpretWeightForHeight(prevRecord!.zscoreWfl!)
            : null;

    bool improved = false;
    String improvementMsg = '';

    // Cek perbaikan berat badan (BB/U)
    if (prevWfa != null && wfa != null) {
      final isPrevPoor =
          prevWfa.status == NutritionalStatus.underweight ||
          prevWfa.status == NutritionalStatus.severelyUnderweight;
      final isNewNormal = wfa.status == NutritionalStatus.normal;
      if (isPrevPoor && isNewNormal) {
        improved = true;
        improvementMsg =
            'Berat badan $childName kini sudah masuk kategori Normal!';
      }
    }

    // Cek perbaikan tinggi badan (TB/U)
    if (prevLhfa != null && lhfa != null) {
      final isPrevPoor =
          prevLhfa.status == NutritionalStatus.stunted ||
          prevLhfa.status == NutritionalStatus.severelyStunted;
      final isNewNormal = lhfa.status == NutritionalStatus.normal;
      if (isPrevPoor && isNewNormal) {
        improved = true;
        improvementMsg =
            'Tinggi badan $childName kini sudah masuk kategori Normal!';
      }
    }

    // Cek perbaikan gizi wasting (BB/TB)
    if (prevWfl != null && wfl != null) {
      final isPrevPoor =
          prevWfl.status == NutritionalStatus.wasted ||
          prevWfl.status == NutritionalStatus.severelyWasted;
      final isNewNormal = wfl.status == NutritionalStatus.normal;
      if (isPrevPoor && isNewNormal) {
        improved = true;
        improvementMsg =
            'Status gizi $childName kini sudah masuk kategori Gizi Baik!';
      }
    }

    if (improved) {
      await NotificationService.instance.showLocalNotification(
        id: 9001,
        title: 'Luar Biasa, Ayah & Bunda! 🎉',
        body:
            'Grafik perkembangan $childName menunjukkan kemajuan pesat. $improvementMsg Teruskan usaha hebatnya! 💪',
        category: 'Pencapaian',
      );
    } else {
      // Jika statusnya belum ideal, kirim rekomendasi gizi/resep pintar
      if (wfa?.status == NutritionalStatus.underweight ||
          wfa?.status == NutritionalStatus.severelyUnderweight) {
        await NotificationService.instance.showLocalNotification(
          id: 9002,
          title: 'Tips Nutrisi untuk $childName 🍲',
          body:
              'Berat badan $childName terindikasi kurang. Yuk sajikan menu MPASI tinggi kalori yang kaya gizi!',
          category: 'Tips Gizi',
        );
      } else if (lhfa?.status == NutritionalStatus.stunted ||
          lhfa?.status == NutritionalStatus.severelyStunted) {
        await NotificationService.instance.showLocalNotification(
          id: 9003,
          title: 'Tips Tumbuh Kembang 🥦',
          body:
              'Tinggi badan $childName terindikasi pendek. Pastikan asupan protein hewani & zat besi harian terpenuhi ya!',
          category: 'Tips Gizi',
        );
      } else {
        // Jika statusnya ideal/normal, kirim apresiasi
        await NotificationService.instance.showLocalNotification(
          id: 9004,
          title: 'Tumbuh Kembang $childName Ideal! 🌟',
          body:
              'Status pertumbuhan $childName saat ini dalam rentang normal & sehat. Teruskan menjaga pola makan & nutrisi si kecil ya, Bunda! ❤️',
          category: 'Pencapaian',
        );
      }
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
    DateTime? measuredAt,
    DateTime? childBirthDate,
    required String gender,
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
        measuredAt: measuredAt,
        childBirthDate: childBirthDate,
        gender: gender,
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

  /// Hitung ulang seluruh rekam data pertumbuhan saat profil anak (gender / tanggal lahir) diperbarui
  Future<void> recalculateForChild(String parentUid, ChildModel child) async {
    try {
      await _repo.recalculateAllRecordsForChild(parentUid, child);
      _ref.invalidate(growthHistoryProvider(child.id));
      _ref.invalidate(latestGrowthProvider(child.id));
      _ref.invalidate(dashboardSummaryProvider(child.id));
    } catch (e) {
      debugPrint('Error in recalculateForChild: $e');
    }
  }
}

final growthNotifierProvider =
    StateNotifierProvider<GrowthNotifier, AsyncValue<void>>((ref) {
      return GrowthNotifier(ref.watch(growthRepositoryProvider), ref);
    });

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
      child ??= await ref.read(childDetailProvider(childId).future);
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
        child.isMale ? 'L' : 'P',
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
