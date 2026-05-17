import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_keys.dart';
import '../../../../core/cache/hive_cache_service.dart';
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
/// Tidak pakai autoDispose supaya state tetap hidup saat navigasi ke child detail
final adminStatsProvider = Provider<AdminStats>((ref) {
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
/// Tidak pakai autoDispose supaya state tidak di-dispose saat admin navigasi ke
/// AdminChildDetailScreen. Dengan begitu ketika back ke dashboard, data sudah
/// ada di memory dan tidak perlu fetch ulang.
final adminChildrenProvider =
    StateNotifierProvider<AdminPaginationNotifier, AdminListState>(
      (ref) => AdminPaginationNotifier(ref.watch(adminRepositoryProvider)),
    );

/// Notifier paginasi admin — kelola state daftar anak dengan load-more, search, filter
/// Dilengkapi caching 2 lapis:
///   1. In-memory  : provider tidak di-dispose saat navigasi ke child detail
///   2. Persistent : Hive cache dengan TTL 30 menit untuk cold-restart cepat
class AdminPaginationNotifier extends StateNotifier<AdminListState> {
  AdminPaginationNotifier(this._repo) : super(AdminListState.initial) {
    debugPrint('🔵 [AdminPaginationNotifier] Constructor called');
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

  /// Reset ke halaman pertama tanpa filter/search, hapus Hive cache terlebih dahulu
  Future<void> refresh() async {
    await _invalidateCache();
    state = AdminListState.initial;
    await _fetchPage();
    // Jalankan lazy-load di background — tidak di-await agar RefreshIndicator
    // selesai setelah _fetchPage (~1-2 dtk), bukan setelah semua health data
    // selesai di-fetch (~7-9 dtk). Data health akan muncul secara progresif.
    if (mounted && state.entries.isNotEmpty) {
      unawaited(lazyLoadHealthData());
    }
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

      if (!mounted) return;
      state = state.copyWith(entries: updatedEntries);
      debugPrint(
        '✅ [AdminPaginationNotifier] Lazy load complete! Updated ${updatedEntries.length} children',
      );

      // Simpan ke Hive cache setelah lazy-load selesai (data sudah lengkap)
      await _saveToCache(updatedEntries);
    } catch (e, stackTrace) {
      debugPrint('❌ [AdminPaginationNotifier] Error during lazy load: $e');
      debugPrint('❌ [AdminPaginationNotifier] StackTrace: $stackTrace');
    }
  }

  // ─── Private ──────────────────────────────────────────────────

  /// Load halaman pertama:
  /// 1. Coba restore dari Hive cache (TTL 30 menit) → skip Firestore
  /// 2. Jika cache miss → fetch Firestore → lazy-load health data → simpan cache
  Future<void> _loadFirstPage() async {
    // Jika state sudah punya entries (provider tidak di-dispose), skip semuanya
    if (state.entries.isNotEmpty) {
      debugPrint(
        '✅ [AdminPaginationNotifier] In-memory state masih ada (${state.entries.length} entries) — skip fetch',
      );
      return;
    }

    // Coba restore dari Hive persistent cache
    final restored = await _tryRestoreFromCache();
    if (restored) return;

    // Cache miss → fetch normal dari Firestore
    await _fetchPage();
    if (mounted && state.entries.isNotEmpty) {
      debugPrint('🔵 [AdminPaginationNotifier] Auto lazy-load after first page...');
      await lazyLoadHealthData();
    }
  }

  /// Coba restore state dari Hive cache, return true jika berhasil
  Future<bool> _tryRestoreFromCache() async {
    try {
      final cache = HiveCacheService.instance;
      final raw = await cache.get<List<dynamic>>(
        CacheKeys.boxAdminDashboard,
        CacheKeys.adminEntriesKey,
      );

      if (raw == null) {
        debugPrint('🔵 [AdminPaginationNotifier] Cache MISS — akan fetch Firestore');
        return false;
      }

      final entries = raw
          .map((e) => AdminChildEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      if (entries.isEmpty) return false;

      if (!mounted) return false;
      state = state.copyWith(
        entries: entries,
        hasMore: false, // semua sudah di-cache
        isLoading: false,
      );

      debugPrint(
        '✅ [AdminPaginationNotifier] Cache HIT — restored ${entries.length} entries dari Hive',
      );
      return true;
    } catch (e) {
      debugPrint('⚠️ [AdminPaginationNotifier] Gagal restore cache: $e');
      return false;
    }
  }

  /// Simpan entries ke Hive dengan TTL 30 menit
  Future<void> _saveToCache(List<AdminChildEntry> entries) async {
    try {
      final payload = entries.map((e) => e.toJson()).toList();
      await HiveCacheService.instance.set(
        CacheKeys.boxAdminDashboard,
        CacheKeys.adminEntriesKey,
        payload,
        ttl: CacheKeys.ttlAdminDashboard,
      );
      debugPrint(
        '✅ [AdminPaginationNotifier] Saved ${entries.length} entries ke Hive cache (TTL 30 menit)',
      );
    } catch (e) {
      debugPrint('⚠️ [AdminPaginationNotifier] Gagal simpan cache: $e');
    }
  }

  /// Hapus Hive cache (dipanggil saat pull-to-refresh)
  Future<void> _invalidateCache() async {
    try {
      await HiveCacheService.instance.delete(
        CacheKeys.boxAdminDashboard,
        CacheKeys.adminEntriesKey,
      );
      debugPrint('🗑️ [AdminPaginationNotifier] Cache invalidated');
    } catch (e) {
      debugPrint('⚠️ [AdminPaginationNotifier] Gagal invalidate cache: $e');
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

      if (!mounted) return;
      state = state.copyWith(
        entries: newEntries,
        lastDocument: result.lastDoc,
        hasMore: result.hasMore,
        isLoading: false,
      );
      debugPrint(
        '✅ [AdminPaginationNotifier] State updated with ${newEntries.length} total entries',
      );
    } on AppException catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] AppException: ${e.message}');
      if (!mounted) return;
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] Error: $e');
      if (!mounted) return;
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
