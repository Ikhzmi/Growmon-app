import 'package:cloud_firestore/cloud_firestore.dart';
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
final adminCitiesProvider = FutureProvider.autoDispose<List<String>>((ref) async {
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
    _loadFirstPage();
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
  }

  // ─── Private ──────────────────────────────────────────────────

  Future<void> _loadFirstPage() => _fetchPage();

  Future<void> _fetchPage({bool isLoadMore = false}) async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final result = await _repo.getChildrenPage(
        lastDoc: isLoadMore ? state.lastDocument : null,
        searchQuery: state.searchQuery.isEmpty ? null : state.searchQuery,
        statusFilter: state.statusFilter,
        cityFilter: state.cityFilter,
      );

      final newEntries =
          isLoadMore ? [...state.entries, ...result.entries] : result.entries;

      state = state.copyWith(
        entries: newEntries,
        lastDocument: result.lastDoc as DocumentSnapshot?,
        hasMore: result.hasMore,
        isLoading: false,
      );
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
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
