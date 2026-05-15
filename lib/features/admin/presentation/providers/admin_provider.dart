import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../data/admin_repository_impl.dart';
import '../../domain/admin_models.dart';
import '../../domain/admin_repository.dart';

// ─── Repository Provider ──────────────────────────────────────

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepositoryImpl();
});

// ─── Stats Provider ───────────────────────────────────────────
/// Stats computed from loaded children entries (no separate queries = no ANR)
final adminStatsProvider = Provider.autoDispose<AdminStats>((ref) {
  final state = ref.watch(adminChildrenProvider);
  if (state.entries.isEmpty) return AdminStats.empty;
  final repo = ref.watch(adminRepositoryProvider) as AdminRepositoryImpl;
  return repo.computeStatsFromEntries(state.entries);
});

// ─── Cities Provider ──────────────────────────────────────────
/// Ambil semua kota/kabupaten yang terdaftar dari profil user
final adminCitiesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  return ref.watch(adminRepositoryProvider).getAllCities();
});

// ─── Paginated Children List ──────────────────────────────────

final adminChildrenProvider =
    StateNotifierProvider.autoDispose<AdminPaginationNotifier, AdminListState>(
      (ref) => AdminPaginationNotifier(ref.watch(adminRepositoryProvider)),
    );

/// Notifier paginasi admin — kelola state daftar anak dengan load-more, search, filter
class AdminPaginationNotifier extends StateNotifier<AdminListState> {
  AdminPaginationNotifier(this._repo) : super(AdminListState.initial) {
    debugPrint('🔵 [AdminPaginationNotifier] Constructor called');
    // Delay initialization to avoid crash during provider creation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint(
        '🔵 [AdminPaginationNotifier] PostFrameCallback - mounted: $mounted',
      );
      if (mounted) {
        debugPrint('🔵 [AdminPaginationNotifier] Loading first page...');
        _loadFirstPage();
      }
    });
  }

  final AdminRepository _repo;

  // ─── Public Actions ───────────────────────────────────────────

  /// Load halaman berikutnya (lazy load saat scroll ke bawah)
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    await _fetchPage(isLoadMore: true);
  }

  /// Search by nama anak / nama ibu — reset paginasi
  Future<void> search(String query) async {
    state = state.copyWith(
      searchQuery: query,
      entries: [],
      clearLastDoc: true,
      hasMore: true,
    );
    await _fetchPage();
  }

  /// Filter by status gizi ('good', 'under', 'severe', null = semua)
  Future<void> filterByStatus(String? status) async {
    state = state.copyWith(
      statusFilter: status,
      clearFilter: status == null,
      entries: [],
      clearLastDoc: true,
      hasMore: true,
    );
    await _fetchPage();
  }

  /// Filter by kota/kabupaten (null = semua kota)
  Future<void> filterByCity(String? city) async {
    state = state.copyWith(
      cityFilter: city,
      clearCityFilter: city == null,
      entries: [],
      clearLastDoc: true,
      hasMore: true,
    );
    await _fetchPage();
  }

  /// Reset ke halaman pertama tanpa filter/search
  Future<void> refresh() async {
    state = AdminListState.initial;
    await _fetchPage();
    // Trigger lazy load after refresh
    await lazyLoadHealthData();
  }

  /// Lazy load health data (growth & KPSP) for all entries
  Future<void> lazyLoadHealthData() async {
    if (state.entries.isEmpty) {
      debugPrint('⚠️ [AdminPaginationNotifier] No entries to lazy load');
      return;
    }

    debugPrint(
      '🔵 [AdminPaginationNotifier] Starting lazy load for ${state.entries.length} children...',
    );

    try {
      // Fetch health data for all children in parallel
      final futures =
          state.entries.map((entry) async {
            debugPrint(
              '🔵 [AdminPaginationNotifier] Fetching health data for ${entry.childName}...',
            );
            final healthData = await _repo.fetchChildHealthData(
              entry.parentUid,
              entry.childId,
            );
            debugPrint(
              '✅ [AdminPaginationNotifier] Got health data for ${entry.childName}: nutrition=${healthData.nutritionalStatus}, kpsp=${healthData.kpspInterpretation}',
            );
            return entry.copyWith(
              nutritionalStatus: healthData.nutritionalStatus,
              kpspInterpretation: healthData.kpspInterpretation,
              lastMeasuredAt: healthData.lastMeasuredAt,
              updateNutritionalStatus: true,
              updateKpspInterpretation: true,
              updateLastMeasuredAt: true,
            );
          }).toList();

      final updatedEntries = await Future.wait(futures);

      state = state.copyWith(entries: updatedEntries);
      debugPrint(
        '✅ [AdminPaginationNotifier] Lazy load complete! Updated ${updatedEntries.length} children',
      );
    } catch (e, stackTrace) {
      debugPrint('❌ [AdminPaginationNotifier] Error during lazy load: $e');
      debugPrint('❌ [AdminPaginationNotifier] StackTrace: $stackTrace');
    }
  }

  // ─── Private ──────────────────────────────────────────────────

  /// Load page pertama lalu langsung lazy-load health data.
  /// Ini memastikan nutritional status tersedia sebelum stats dirender.
  Future<void> _loadFirstPage() async {
    await _fetchPage();
    if (mounted && state.entries.isNotEmpty) {
      debugPrint('🔵 [AdminPaginationNotifier] Auto lazy-load after first page...');
      await lazyLoadHealthData();
    }
  }

  Future<void> _fetchPage({bool isLoadMore = false}) async {
    if (state.isLoading) return;
    debugPrint(
      '🔵 [AdminPaginationNotifier] Fetching page... isLoadMore: $isLoadMore',
    );
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      debugPrint('🔵 [AdminPaginationNotifier] Calling repository...');
      final result = await _repo.getChildrenPage(
        lastDoc: isLoadMore ? state.lastDocument : null,
        searchQuery: state.searchQuery.isEmpty ? null : state.searchQuery,
        statusFilter: state.statusFilter,
        cityFilter: state.cityFilter,
      );

      debugPrint(
        '✅ [AdminPaginationNotifier] Got ${result.entries.length} entries',
      );
      final newEntries =
          isLoadMore ? [...state.entries, ...result.entries] : result.entries;

      state = state.copyWith(
        entries: newEntries,
        lastDocument: result.lastDoc, // int offset, not DocumentSnapshot
        hasMore: result.hasMore,
        isLoading: false,
      );
      debugPrint(
        '✅ [AdminPaginationNotifier] State updated with ${newEntries.length} total entries',
      );
    } on AppException catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] AppException: ${e.message}');
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] Error: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal mengambil data. Coba lagi.',
      );
    }
  }
}

// ─── Export Providers ─────────────────────────────────────────

final exportPdfProvider = FutureProvider.autoDispose
    .family<List<int>, List<AdminChildEntry>>((ref, entries) async {
      final bytes = await ref.watch(adminRepositoryProvider).exportPdf(entries);
      return bytes;
    });

final exportExcelProvider = FutureProvider.autoDispose
    .family<List<int>, List<AdminChildEntry>>((ref, entries) async {
      return ref.watch(adminRepositoryProvider).exportExcel(entries);
    });
