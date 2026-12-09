import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/cache_keys.dart';
import '../../../../core/cache/hive_cache_service.dart';
import '../../../../core/errors/app_exception.dart';
import '../../data/admin_repository_impl.dart';
import '../../domain/admin_models.dart';
import '../../domain/admin_repository.dart';


final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return AdminRepositoryImpl();
});

/// Stats computed from loaded children entries (no separate queries = no ANR)
/// Tidak pakai autoDispose supaya state tetap hidup saat navigasi ke child detail
final adminStatsProvider = Provider<AdminStats>((ref) {
  final state = ref.watch(adminChildrenProvider);
  if (state.entries.isEmpty) return AdminStats.empty;
  final repo = ref.watch(adminRepositoryProvider) as AdminRepositoryImpl;
  return repo.computeStatsFromEntries(state.entries);
});

/// Ambil semua kota/kabupaten yang terdaftar dari profil user
final adminCitiesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  return ref.watch(adminRepositoryProvider).getAllCities();
});

/// Pilihan filter wilayah, dibangun dari data anak yang benar-benar ada.
/// Opsi selalu diambil dari data lengkap (bukan hasil filter) supaya tidak
/// pernah muncul kombinasi yang berujung nol hasil.
final adminRegionOptionsProvider = Provider<AdminRegionOptions>((ref) {
  final entries = ref.watch(adminChildrenProvider).entries;
  return AdminRegionOptions.fromEntries(entries);
});

/// Opsi provinsi → kota → kecamatan → kelurahan untuk filter wilayah admin
class AdminRegionOptions {
  const AdminRegionOptions({
    this.provinces = const {},
    this.cities = const {},
    this.districts = const {},
    this.villages = const {},
  });

  final Map<String, Set<String>> provinces;
  final Map<String, Set<String>> cities;
  final Map<String, Set<String>> districts;
  final Map<String, Set<String>> villages;

  bool get isEmpty =>
      provinces.isEmpty &&
      cities.isEmpty &&
      districts.isEmpty &&
      villages.isEmpty;

  static AdminRegionOptions fromEntries(List<AdminChildEntry> entries) {
    final provinces = <String, Set<String>>{};
    final cities = <String, Set<String>>{};
    final districts = <String, Set<String>>{};
    final villages = <String, Set<String>>{};

    for (final e in entries) {
      final province = _clean(e.province);
      final city = _clean(e.city);
      final district = _clean(e.district);
      final village = _clean(e.village);

      if (province != null) provinces.putIfAbsent(province, () => <String>{});
      if (city != null) {
        cities.putIfAbsent(city, () => <String>{});
        if (province != null) provinces[province]!.add(city);
      }
      if (district != null) {
        districts.putIfAbsent(district, () => <String>{});
        if (city != null) cities[city]!.add(district);
      }
      if (village != null) {
        villages.putIfAbsent(village, () => <String>{});
        if (district != null) districts[district]!.add(village);
      }
    }

    return AdminRegionOptions(
      provinces: provinces,
      cities: cities,
      districts: districts,
      villages: villages,
    );
  }

  /// Semua provinsi (urut abjad)
  List<String> get allProvinces => provinces.keys.toList()..sort();

  /// Semua nama kota (lintas provinsi, urut abjad)
  List<String> get allCities => cities.keys.toList()..sort();

  /// Kota/kabupaten di dalam [province]
  List<String> citiesOf(String province) =>
      (provinces[province] ?? const <String>{}).toList()..sort();

  /// Kecamatan di dalam [city]
  List<String> districtsOf(String city) =>
      (cities[city] ?? const <String>{}).toList()..sort();

  /// Kelurahan/desa di dalam [district]
  List<String> villagesOf(String district) =>
      (districts[district] ?? const <String>{}).toList()..sort();

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadFirstPage();
      }
    });
  }

  final AdminRepository _repo;

  /// Naik setiap kali filter berubah / refresh, supaya hasil fetch yang
  /// sudah kedaluwarsa (mis. filter lama masih loading) tidak menimpa state terbaru.
  int _requestId = 0;

  /// Load halaman berikutnya (lazy load saat scroll ke bawah)
  Future<void> loadMore() async {
    if (state.isLoading || !state.hasMore) return;
    await _fetchPage(isLoadMore: true);
  }

  /// Search by nama anak / nama ibu — reset paginasi
  Future<void> search(String query) async {
    if (state.searchQuery == query) return;
    await _applyQuery(state.copyWith(searchQuery: query));
  }

  /// Filter by status gizi (label tabel seperti 'Gizi Baik', null = semua)
  Future<void> filterByStatus(String? status) async {
    if (state.statusFilter == status) return;
    await _applyQuery(
      state.copyWith(
        statusFilter: status,
        clearStatusFilter: status == null,
      ),
    );
  }

  /// Filter wilayah sekaligus: provinsi → kota → kecamatan → kelurahan
  /// Level di bawahnya otomatis kosong bila level di atasnya berubah,
  /// supaya tidak ada filter kombinasi yang mustahil (hasil kosong).
  Future<void> filterByRegion({
    String? province,
    String? city,
    String? district,
    String? village,
  }) async {
    final provinceChanged = province != state.provinceFilter;
    final cityChanged = city != state.cityFilter;
    final districtChanged = district != state.districtFilter;

    final next = state.copyWith(
      provinceFilter: province,
      clearProvinceFilter: province == null,
      cityFilter: provinceChanged ? null : city,
      clearCityFilter: provinceChanged || city == null,
      districtFilter: provinceChanged || cityChanged ? null : district,
      clearDistrictFilter: provinceChanged || cityChanged || district == null,
      villageFilter:
          provinceChanged || cityChanged || districtChanged ? null : village,
      clearVillageFilter:
          provinceChanged || cityChanged || districtChanged || village == null,
    );

    if (_sameQuery(state, next)) return;
    await _applyQuery(next);
  }

  /// Urutkan data (terbaru / terlama) — tidak perlu fetch ulang
  void setSort(AdminSort sort) {
    if (state.sort == sort) return;
    state = state.copyWith(sort: sort);
  }

  /// Reset semua filter & search ke kondisi awal, lalu ambil ulang halaman pertama
  Future<void> clearFilters() async {
    if (!state.hasActiveFilter && state.sort == AdminSort.newest) return;
    await _applyQuery(AdminListState.initial);
  }

  /// Terapkan state filter baru dan ambil ulang data dari halaman pertama
  Future<void> _applyQuery(AdminListState next) async {
    final requestId = ++_requestId;
    state = next.copyWith(
      entries: const [],
      clearLastDoc: true,
      hasMore: true,
      isLoading: true,
      clearError: true,
    );
    await _fetchPage(requestId: requestId);
  }

  static bool _sameQuery(AdminListState a, AdminListState b) =>
      a.provinceFilter == b.provinceFilter &&
      a.cityFilter == b.cityFilter &&
      a.districtFilter == b.districtFilter &&
      a.villageFilter == b.villageFilter;

  /// Refresh data (pull-to-refresh / tombol coba lagi).
  /// Filter yang sedang aktif tetap dipertahankan, hanya cache yang dihapus.
  Future<void> refresh() async {
    await _invalidateCache();
    final requestId = ++_requestId;
    state = state.copyWith(
      entries: const [],
      clearLastDoc: true,
      hasMore: true,
      isLoading: true,
      clearError: true,
    );
    await _fetchPage(requestId: requestId);
    if (mounted && state.entries.isNotEmpty) {
      unawaited(lazyLoadHealthData());
    }
  }

  /// Lazy load health data (growth & KPSP) for all entries
  Future<void> lazyLoadHealthData() async {
    if (state.entries.isEmpty) {
      return;
    }

    try {
      final current = state.entries;
      final futures =
          current.map((entry) async {
            final healthData = await _repo.fetchChildHealthData(
              entry.parentUid,
              entry.childId,
            );
            return entry.copyWith(
              weightForHeight: healthData.weightForHeight,
              weightForHeightStatus: healthData.weightForHeightStatus,
              kpspInterpretation: healthData.kpspInterpretation,
              lastMeasuredAt: healthData.lastMeasuredAt,
              updateWeightForHeight: true,
              updateKpspInterpretation: true,
              updateLastMeasuredAt: true,
            );
          }).toList();

      final updatedEntries = await Future.wait(futures);

      if (!mounted) return;

      // Filter berubah saat health data masih jalan → buang hasil yang basi
      final latest = state.entries;
      if (latest.length != current.length ||
          latest.isEmpty ||
          latest.first.childId != current.first.childId) {
        return;
      }

      state = state.copyWith(entries: updatedEntries);

      await _saveToCache(updatedEntries);
    } catch (e, stackTrace) {
      debugPrint('❌ [AdminPaginationNotifier] Error during lazy load: $e');
      debugPrint('❌ [AdminPaginationNotifier] StackTrace: $stackTrace');
    }
  }


  /// Load halaman pertama:
  /// 1. Coba restore dari Hive cache (TTL 30 menit) → skip Firestore
  /// 2. Jika cache miss → fetch Firestore → lazy-load health data → simpan cache
  Future<void> _loadFirstPage() async {
    if (state.entries.isNotEmpty) {
      return;
    }

    final restored = await _tryRestoreFromCache();
    if (restored) return;

    final requestId = ++_requestId;
    await _fetchPage(requestId: requestId);
    if (mounted && state.entries.isNotEmpty) {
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
        return false;
      }

      final entries = raw
          .map((e) => AdminChildEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      if (entries.isEmpty) return false;

      if (!mounted) return false;
      state = state.copyWith(
        entries: entries,
        hasMore: false,
        isLoading: false,
      );

      return true;
    } catch (e) {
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
    } catch (e) {
    }
  }

  /// Hapus Hive cache (dipanggil saat pull-to-refresh)
  Future<void> _invalidateCache() async {
    try {
      await HiveCacheService.instance.delete(
        CacheKeys.boxAdminDashboard,
        CacheKeys.adminEntriesKey,
      );
    } catch (e) {
    }
  }

  Future<void> _fetchPage({bool isLoadMore = false, int? requestId}) async {
    if (isLoadMore && state.isLoading) return;
    final request = requestId ?? _requestId;
    if (requestId == null) {
      state = state.copyWith(isLoading: true, clearError: true);
    }

    try {
      final result = await _repo.getChildrenPage(
        lastDoc: isLoadMore ? state.lastDocument : null,
        searchQuery: state.searchQuery.isEmpty ? null : state.searchQuery,
        statusFilter: state.statusFilter,
        provinceFilter: state.provinceFilter,
        cityFilter: state.cityFilter,
        kecamatanFilter: state.districtFilter,
        kelurahanFilter: state.villageFilter,
        sortBy: state.sort.name,
      );

      // Filter berubah saat request ini berjalan → abaikan hasil basi
      if (!mounted || request != _requestId) return;

      final newEntries =
          isLoadMore ? [...state.entries, ...result.entries] : result.entries;

      state = state.copyWith(
        entries: newEntries,
        lastDocument: result.lastDoc,
        hasMore: result.hasMore,
        isLoading: false,
      );
    } on AppException catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] AppException: ${e.message}');
      if (!mounted || request != _requestId) return;
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      debugPrint('❌ [AdminPaginationNotifier] Error: $e');
      if (!mounted || request != _requestId) return;
      state = state.copyWith(
        isLoading: false,
        error: 'Gagal mengambil data. Coba lagi.',
      );
    }
  }
}


final exportPdfProvider = FutureProvider.autoDispose
    .family<List<int>, List<AdminChildEntry>>((ref, entries) async {
      final bytes = await ref.watch(adminRepositoryProvider).exportPdf(entries);
      return bytes;
    });

final exportExcelProvider = FutureProvider.autoDispose
    .family<List<int>, List<AdminChildEntry>>((ref, entries) async {
      return ref.watch(adminRepositoryProvider).exportExcel(entries);
    });
