import '../../../shared/models/growth_data_model.dart';

/// Interface repository untuk growth records
abstract class GrowthRepository {
  /// Simpan/update record pengukuran baru (sudah termasuk Z-Score yang dihitung)
  /// [gender] diperlukan untuk menghitung Z-Score yang akurat (laki-laki atau perempuan)
  Future<String> saveGrowthRecord(GrowthDataModel record, {required String gender});

  /// Ambil record terbaru satu anak — untuk dashboard card
  Future<GrowthDataModel?> getLatestRecord(String parentUid, String childId);

  /// Ambil semua history pengukuran satu anak — untuk chart fl_chart
  Future<List<GrowthDataModel>> getGrowthHistory(
    String parentUid,
    String childId,
  );

  /// Stream record terbaru realtime — untuk home screen
  Stream<GrowthDataModel?> watchLatestRecord(String parentUid, String childId);

  /// Hapus satu record
  Future<void> deleteRecord(String parentUid, String childId, String recordId);

  /// Hitung ulang seluruh Z-Score rekam pertumbuhan saat profil anak (gender / tanggal lahir) diperbarui
  Future<void> recalculateAllRecordsForChild(String parentUid, dynamic child);
}
