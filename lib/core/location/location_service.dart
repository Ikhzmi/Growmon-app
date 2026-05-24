import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../cache/cache_keys.dart';
import '../cache/hive_cache_service.dart';
import '../network/connectivity_service.dart';

/// Model sederhana untuk data wilayah
class LocationItem {
  final String id;
  final String name;

  LocationItem({required this.id, required this.name});

  factory LocationItem.fromJson(Map<String, dynamic> json) {
    return LocationItem(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };
}

class LocationService {
  LocationService._();
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();

  final _cache = HiveCacheService.instance;
  final String _baseUrl = 'https://www.emsifa.com/api-wilayah-indonesia/api';

  /// Helper untuk menormalisasi string perbandingan wilayah
  String _normalize(String val) {
    return val
        .toUpperCase()
        .replaceAll('KABUPATEN', '')
        .replaceAll('KOTA', '')
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
  }

  /// Mengecek apakah data lokasi untuk kota tertentu sudah tercache
  Future<bool> isCityCached(String cityName) async {
    final cachedDistricts = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      CacheKeys.districtsKey(cityName),
    );
    return cachedDistricts != null && cachedDistricts.isNotEmpty;
  }

  /// Mengambil daftar Kecamatan (districts) dari cache
  Future<List<LocationItem>> getCachedDistricts(String cityName) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      CacheKeys.districtsKey(cityName),
    );
    if (cached == null) return [];
    return cached
        .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Mengambil daftar Kelurahan/Desa (villages) dari cache berdasarkan districtId
  /// Jika cache kosong dan online, langsung fetch dari API dan cache
  Future<List<LocationItem>> getCachedVillages(String districtId) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      CacheKeys.villagesKey(districtId),
    );
    if (cached != null && cached.isNotEmpty) {
      return cached
          .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    // Fallback: Jika cache kosong tapi online, fetch dari API
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline) {
      try {
        debugPrint('🌐 Cache Kelurahan kosong, fetching dari API untuk district: $districtId');
        final vilRes = await http.get(
          Uri.parse('$_baseUrl/villages/$districtId.json'),
        ).timeout(const Duration(seconds: 10));

        if (vilRes.statusCode == 200) {
          final List<dynamic> villages = jsonDecode(vilRes.body);
          final List<Map<String, dynamic>> villageItems = villages
              .map((v) => {
                    'id': v['id'],
                    'name': v['name'],
                  })
              .toList();

          // Simpan hasil fetch ke Hive cache
          await _cache.set(
            CacheKeys.boxLocationCache,
            CacheKeys.villagesKey(districtId),
            villageItems,
            ttl: CacheKeys.ttlThirtyDays,
          );

          return villageItems
              .map((e) => LocationItem.fromJson(e))
              .toList();
        }
      } catch (e) {
        debugPrint('❌ Gagal fetch Kelurahan dari API fallback: $e');
      }
    }

    return [];
  }

  /// Helper untuk membuat request HTTP dengan timeout
  Future<http.Response?> _fetchWithTimeout(String url) async {
    try {
      return await http.get(Uri.parse(url)).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          debugPrint('⏱️ Timeout fetching: $url');
          return http.Response('Timeout', 408);
        },
      );
    } catch (e) {
      debugPrint('❌ HTTP error: $e');
      return null;
    }
  }

  /// Mengunduh data Kecamatan saja untuk kota tertentu
  /// Villages akan di-download secara lazy saat user memilih kecamatan
  Future<void> preCacheLocationsForCity({
    required String provinceName,
    required String cityName,
  }) async {
    final isOnline = ConnectivityService.instance.currentStatus;
    if (!isOnline) {
      debugPrint('🔌 Offline: Skip pre-caching lokasi untuk $cityName');
      return;
    }

    // Cek apakah districts sudah di-cache
    final cached = await getCachedDistricts(cityName);
    if (cached.isNotEmpty) {
      debugPrint('📦 Districts sudah ter-cache untuk $cityName, skip...');
      return;
    }

    try {
      debugPrint('📥 Memulai pre-caching wilayah untuk $cityName ($provinceName)...');

      // 1. Ambil Provinsi untuk mencari id-nya
      final provRes = await _fetchWithTimeout('$_baseUrl/provinces.json');
      if (provRes == null || provRes.statusCode != 200) {
        debugPrint('❌ Gagal memuat daftar provinsi');
        return;
      }

      final List<dynamic> provinces = jsonDecode(provRes.body);
      String? provinceId;
      final targetProvNormalized = _normalize(provinceName);

      for (final p in provinces) {
        if (_normalize(p['name'] as String) == targetProvNormalized) {
          provinceId = p['id'] as String;
          break;
        }
      }

      if (provinceId == null) {
        debugPrint('⚠️ Provinsi tidak ditemukan di API: $provinceName');
        return;
      }

      // 2. Ambil Kabupaten/Kota berdasarkan provinceId
      final regRes = await _fetchWithTimeout('$_baseUrl/regencies/$provinceId.json');
      if (regRes == null || regRes.statusCode != 200) {
        debugPrint('❌ Gagal memuat daftar kota/kabupaten');
        return;
      }

      final List<dynamic> regencies = jsonDecode(regRes.body);
      String? regencyId;
      final targetCityNormalized = _normalize(cityName);

      for (final r in regencies) {
        if (_normalize(r['name'] as String) == targetCityNormalized) {
          regencyId = r['id'] as String;
          break;
        }
      }

      if (regencyId == null) {
        debugPrint('⚠️ Kota/Kabupaten tidak ditemukan di API: $cityName');
        return;
      }

      // 3. Ambil Kecamatan berdasarkan regencyId
      final distRes = await _fetchWithTimeout('$_baseUrl/districts/$regencyId.json');
      if (distRes == null || distRes.statusCode != 200) {
        debugPrint('❌ Gagal memuat daftar kecamatan');
        return;
      }

      final List<dynamic> districts = jsonDecode(distRes.body);
      final List<Map<String, dynamic>> districtItems = [];

      for (final d in districts) {
        districtItems.add({
          'id': d['id'],
          'name': d['name'],
        });
      }

      // Simpan Kecamatan ke Hive
      await _cache.set(
        CacheKeys.boxLocationCache,
        CacheKeys.districtsKey(cityName),
        districtItems,
        ttl: CacheKeys.ttlThirtyDays,
      );
      debugPrint('✅ Berhasil mencache ${districtItems.length} Kecamatan untuk kota $cityName');
      // Villages akan di-download secara lazy saat user memilih kecamatan (lihat getCachedVillages)
    } catch (e) {
      debugPrint('❌ Gagal melakukan pre-cache lokasi: $e');
    }
  }

  /// Mengambil daftar Provinsi dari API
  Future<List<LocationItem>> getProvinces() async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      'api_provinces',
    );
    if (cached != null && cached.isNotEmpty) {
      return cached
          .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline) {
      try {
        final res = await http.get(Uri.parse('$_baseUrl/provinces.json')).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          final items = list.map((e) => {'id': e['id'].toString(), 'name': e['name'].toString()}).toList();
          await _cache.set(CacheKeys.boxLocationCache, 'api_provinces', items, ttl: CacheKeys.ttlThirtyDays);
          return items.map((e) => LocationItem.fromJson(e)).toList();
        }
      } catch (e) {
        debugPrint('Error fetching provinces: $e');
      }
    }
    return [];
  }

  /// Mengambil daftar Kabupaten/Kota berdasarkan provinceId
  Future<List<LocationItem>> getRegencies(String provinceId) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      'api_regencies_$provinceId',
    );
    if (cached != null && cached.isNotEmpty) {
      return cached
          .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline) {
      try {
        final res = await http.get(Uri.parse('$_baseUrl/regencies/$provinceId.json')).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          final items = list.map((e) => {'id': e['id'].toString(), 'name': e['name'].toString()}).toList();
          await _cache.set(CacheKeys.boxLocationCache, 'api_regencies_$provinceId', items, ttl: CacheKeys.ttlThirtyDays);
          return items.map((e) => LocationItem.fromJson(e)).toList();
        }
      } catch (e) {
        debugPrint('Error fetching regencies: $e');
      }
    }
    return [];
  }

  /// Mengambil daftar Kecamatan berdasarkan regencyId
  Future<List<LocationItem>> getDistricts(String regencyId) async {
    final cached = await _cache.get<List<dynamic>>(
      CacheKeys.boxLocationCache,
      'api_districts_$regencyId',
    );
    if (cached != null && cached.isNotEmpty) {
      return cached
          .map((e) => LocationItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
    final isOnline = ConnectivityService.instance.currentStatus;
    if (isOnline) {
      try {
        final res = await http.get(Uri.parse('$_baseUrl/districts/$regencyId.json')).timeout(const Duration(seconds: 10));
        if (res.statusCode == 200) {
          final List<dynamic> list = jsonDecode(res.body);
          final items = list.map((e) => {'id': e['id'].toString(), 'name': e['name'].toString()}).toList();
          await _cache.set(CacheKeys.boxLocationCache, 'api_districts_$regencyId', items, ttl: CacheKeys.ttlThirtyDays);
          return items.map((e) => LocationItem.fromJson(e)).toList();
        }
      } catch (e) {
        debugPrint('Error fetching districts: $e');
      }
    }
    return [];
  }

  /// Mengambil daftar Kelurahan berdasarkan districtId
  Future<List<LocationItem>> getVillages(String districtId) async {
    return getCachedVillages(districtId);
  }
}
