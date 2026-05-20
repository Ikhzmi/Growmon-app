import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/parent_model.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../growth/presentation/providers/growth_provider.dart';
import '../../data/onboarding_repository_impl.dart';
import '../../domain/onboarding_repository.dart';

// ─── Repository Provider ─────────────────────────────────────

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepositoryImpl();
});

// ─── Onboarding Complete Check ────────────────────────────────
/// Dev B: watch ini untuk redirect ortu ke onboarding jika belum lengkap
final onboardingCompleteProvider = FutureProvider<bool>((ref) async {
  final auth = ref.watch(authStateProvider);
  return auth.when(
    data: (user) async {
      if (user == null) return false;
      return ref
          .watch(onboardingRepositoryProvider)
          .isParentProfileComplete(user.uid);
    },
    loading: () async => false,
    error: (_, __) async => false,
  );
});

// ─── Onboarding Notifier — 3-step parent form ────────────────

class OnboardingNotifier extends StateNotifier<AsyncValue<void>> {
  OnboardingNotifier(this._repo, this._uid)
    : super(const AsyncValue.data(null));

  final OnboardingRepository _repo;
  final String _uid;

  /// Simpan data step-by-step. Step 1,2,3 → langsung ke Firestore
  Future<bool> saveStep(ParentModel profile, {required int step}) async {
    state = const AsyncValue.loading();
    try {
      await _repo.saveParentProfile(profile, step: step);
      state = const AsyncValue.data(null);
      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(
        NetworkException('Gagal menyimpan data. Coba lagi.'),
        StackTrace.current,
      );
      return false;
    }
  }

  /// Simpan profil parent (untuk edit profile)
  Future<bool> saveParentProfile(
    ParentModel profile, {
    required int step,
  }) async {
    return saveStep(profile, step: step);
  }

  String get uid => _uid;
}

final onboardingNotifierProvider =
    StateNotifierProvider<OnboardingNotifier, AsyncValue<void>>((ref) {
      final auth = ref.watch(authStateProvider);
      final uid = auth.asData?.value?.uid ?? '';
      return OnboardingNotifier(ref.watch(onboardingRepositoryProvider), uid);
    });

// ─── Child CRUD Notifier ──────────────────────────────────────

class ChildNotifier extends StateNotifier<AsyncValue<void>> {
  ChildNotifier(this._repo, this._ref) : super(const AsyncValue.data(null));

  final OnboardingRepository _repo;
  final Ref _ref;

  /// Tambah anak baru → return childId
  Future<String?> addChild(ChildModel child) async {
    state = const AsyncValue.loading();
    try {
      final id = await _repo.addChild(child);
      state = const AsyncValue.data(null);
      return id;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return null;
    }
  }

  /// Update data anak
  Future<bool> updateChild(ChildModel child) async {
    state = const AsyncValue.loading();
    try {
      await _repo.updateChild(child);
      state = const AsyncValue.data(null);

      // Invalidate all providers related to this child to ensure cache consistency and UI update!
      _ref.invalidate(childDetailProvider(child.id));
      _ref.invalidate(childrenProvider);
      _ref.invalidate(selectedChildProvider);
      _ref.invalidate(latestGrowthProvider(child.id));
      _ref.invalidate(growthHistoryProvider(child.id));
      _ref.invalidate(dashboardSummaryProvider(child.id));

      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  /// Hapus anak (soft delete)
  Future<bool> deleteChild(String parentUid, String childId) async {
    state = const AsyncValue.loading();
    try {
      await _repo.deleteChild(parentUid, childId);
      state = const AsyncValue.data(null);
      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  /// Get child detail
  Future<ChildModel?> getChild(String parentUid, String childId) async {
    try {
      return await _repo.getChild(parentUid, childId);
    } catch (e) {
      return null;
    }
  }
}

final childNotifierProvider =
    StateNotifierProvider<ChildNotifier, AsyncValue<void>>((ref) {
      return ChildNotifier(ref.watch(onboardingRepositoryProvider), ref);
    });

// ─── Child Detail Provider ────────────────────────────────────
/// Dev B: watch childDetailProvider(childId) di halaman detail anak
final childDetailProvider = FutureProvider.family<ChildModel?, String>((
  ref,
  childId,
) async {
  final auth = ref.watch(authStateProvider);
  final uid = auth.asData?.value?.uid;
  if (uid == null) return null;
  return ref.watch(onboardingRepositoryProvider).getChild(uid, childId);
});
