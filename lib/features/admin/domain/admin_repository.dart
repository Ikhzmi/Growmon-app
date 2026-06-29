import 'dart:typed_data';
import 'admin_models.dart';

/// Abstract interface AdminRepository
/// Semua operasi read admin melalui interface ini
abstract class AdminRepository {
  /// Hitung statistik global:
  /// total anak, gizi baik, gizi kurang, gizi buruk, gizi lebih, belum diukur
  Future<AdminStats> getStats();

  /// Ambil satu halaman data anak (20 per halaman).
  /// [lastDoc] = null → halaman pertama
  /// [searchQuery] → filter by nama anak atau nama ibu (case-insensitive prefix)
  /// [statusFilter] → filter by nutritional_status ('good','under','severe', null = semua)
  /// [cityFilter] → filter by kota/kabupaten
  Future<({List<AdminChildEntry> entries, dynamic lastDoc, bool hasMore})>
  getChildrenPage({
    dynamic lastDoc,
    String? searchQuery,
    String? statusFilter,
    String? cityFilter,
    String? provinceFilter,
    String? kecamatanFilter,
    String? kelurahanFilter,
    String? sortBy,
  });

  /// Ambil semua kota/kabupaten yang terdaftar dari user profiles
  Future<List<String>> getAllCities();

  /// Lazy load growth and KPSP data for a single child
  Future<
    ({
      String? weightForHeight,
      String? weightForHeightStatus,
      String? kpspInterpretation,
      DateTime? lastMeasuredAt,
    })
  >
  fetchChildHealthData(String parentUid, String childId);

  /// Fetch full child details with growth and KPSP records
  Future<AdminChildDetail?> fetchChildDetail(String parentUid, String childId);

  /// Get parent profile by UID
  Future<Map<String, dynamic>?> getParentProfile(String parentUid);

  /// Generate laporan PDF dari data yang sudah diambil.
  /// Return raw bytes — bisa save ke file atau share.
  Future<Uint8List> exportPdf(List<AdminChildEntry> data);

  /// Generate laporan Excel dari data yang sudah diambil.
  /// Return raw bytes.
  Future<List<int>> exportExcel(List<AdminChildEntry> data);
}
