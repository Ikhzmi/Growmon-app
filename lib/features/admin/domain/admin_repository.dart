import 'dart:typed_data';
import 'admin_models.dart';

/// Abstract interface AdminRepository
/// Semua operasi read admin melalui interface ini
abstract class AdminRepository {
  /// Hitung statistik global:
  /// total anak, gizi baik, gizi kurang, gizi buruk
  Future<AdminStats> getStats();

  /// Ambil satu halaman data anak (20 per halaman).
  /// [lastDoc] = null → halaman pertama
  /// [searchQuery] → filter by nama anak atau nama ibu (case-insensitive prefix)
  /// [statusFilter] → filter by nutritional_status ('good','under','severe', null = semua)
  Future<({List<AdminChildEntry> entries, dynamic lastDoc, bool hasMore})>
  getChildrenPage({dynamic lastDoc, String? searchQuery, String? statusFilter});

  /// Generate laporan PDF dari data yang sudah diambil.
  /// Return raw bytes — Dev B bisa save ke file atau share.
  Future<Uint8List> exportPdf(List<AdminChildEntry> data);

  /// Generate laporan Excel dari data yang sudah diambil.
  /// Return raw bytes.
  Future<List<int>> exportExcel(List<AdminChildEntry> data);
}
