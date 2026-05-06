import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/kpsp_engine.dart';
import '../../../../shared/models/kpsp_result_model.dart';
import '../../data/kpsp_repository_impl.dart';
import '../../domain/kpsp_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

// ─── Repository Provider ─────────────────────────────────────

final kpspRepositoryProvider = Provider<KpspRepository>((ref) {
  return KpspRepositoryImpl();
});

// ─── Questions Provider ───────────────────────────────────────
/// ✅ Siap (Sprint 3)
/// Dev B: watch ini untuk mendapatkan list pertanyaan KPSP
/// Contoh: ref.watch(kpspQuestionsProvider(12)) → 10 pertanyaan usia 12 bulan
final kpspQuestionsProvider = Provider.family<List<KpspQuestion>, int>((
  ref,
  ageMonths,
) {
  return ref.watch(kpspRepositoryProvider).getQuestions(ageMonths);
});

// ─── Latest Result Provider ───────────────────────────────────
/// ✅ Siap (Sprint 3)
/// Dev B: watch ini untuk hasil KPSP terakhir satu anak
/// Contoh: ref.watch(kpspResultProvider(childId))
final kpspResultProvider = FutureProvider.autoDispose
    .family<KpspResultModel?, String>((ref, childId) async {
      final authState = ref.watch(authStateProvider);
      return authState.when(
        data: (user) async {
          if (user == null) return null;
          return ref
              .watch(kpspRepositoryProvider)
              .getLatestResult(parentUid: user.uid, childId: childId);
        },
        loading: () async => null,
        error: (e, st) async => null,
      );
    });

// ─── History Provider ─────────────────────────────────────────
/// ✅ Siap (Sprint 3)
/// Dev B: watch ini untuk riwayat semua evaluasi KPSP satu anak
final kpspHistoryProvider = FutureProvider.autoDispose
    .family<List<KpspResultModel>, String>((ref, childId) async {
      final authState = ref.watch(authStateProvider);
      return authState.when(
        data: (user) async {
          if (user == null) return [];
          return ref
              .watch(kpspRepositoryProvider)
              .getResultHistory(parentUid: user.uid, childId: childId);
        },
        loading: () async => [],
        error: (e, st) async => [],
      );
    });

// ─── KPSP Notifier — Save & Refresh ──────────────────────────
/// Dev B: gunakan notifier ini untuk submit jawaban KPSP
/// ref.read(kpspNotifierProvider(childId).notifier).submit(answers, ageGroup)

class KpspNotifier
    extends AutoDisposeFamilyAsyncNotifier<KpspResultModel?, String> {
  @override
  Future<KpspResultModel?> build(String arg) async {
    // Load latest result as initial state
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    try {
      return await ref
          .read(kpspRepositoryProvider)
          .getLatestResult(parentUid: user.uid, childId: arg);
    } catch (_) {
      return null;
    }
  }

  /// Submit jawaban KPSP dan simpan ke Firestore
  /// [answers] map: {'q1': true, 'q2': false, ...}
  /// [ageGroup] kelompok usia KPSP yang dipakai (6/9/12/15/18/21/24)
  Future<bool> submit({
    required Map<String, bool> answers,
    required int ageGroup,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('❌ KPSP Submit - User tidak terautentikasi');
      state = AsyncValue.error(
        NetworkException('User tidak terautentikasi'),
        StackTrace.current,
      );
      return false;
    }

    debugPrint('🔵 KPSP Submit - Start for child: $arg, ageGroup: $ageGroup');
    debugPrint('🔵 KPSP Submit - Answers: $answers');

    state = const AsyncValue.loading();
    try {
      // Buat model hasil KPSP
      final result = KpspResultModel.fromScore(
        id: '', // ID akan di-generate oleh Firestore
        childId: arg,
        ageGroup: ageGroup,
        answers: answers,
      );

      debugPrint(
        '🔵 KPSP Submit - Result created: score=${result.score}, interpretation=${result.interpretation.label}',
      );

      // Simpan ke Firestore dan dapatkan ID dokumen
      final savedId = await ref
          .read(kpspRepositoryProvider)
          .saveResult(parentUid: user.uid, result: result);

      debugPrint('✅ KPSP Submit - Saved with ID: $savedId');

      // Reload hasil terbaru dari Firestore untuk memastikan data tersinkronisasi
      final saved = await ref
          .read(kpspRepositoryProvider)
          .getLatestResult(parentUid: user.uid, childId: arg);

      debugPrint('✅ KPSP Submit - Reloaded result: ${saved?.id}');

      state = AsyncValue.data(saved);

      // Invalidate semua KPSP providers untuk refresh data
      ref.invalidate(kpspHistoryProvider(arg));
      ref.invalidate(kpspResultProvider(arg));

      debugPrint('✅ KPSP Submit - Complete!');
      return true;
    } on AppException catch (e) {
      debugPrint('❌ KPSP Submit - AppException: $e');
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e, stackTrace) {
      debugPrint('❌ KPSP Submit - Error: $e');
      debugPrint('❌ Stack trace: $stackTrace');
      state = AsyncValue.error(
        NetworkException('Gagal menyimpan evaluasi KPSP: $e'),
        StackTrace.current,
      );
      return false;
    }
  }
}

final kpspNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<KpspNotifier, KpspResultModel?, String>(() => KpspNotifier());
