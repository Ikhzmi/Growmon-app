import '../models/child_model.dart';
import '../models/growth_data_model.dart';
import '../models/kpsp_result_model.dart';

/// Mock data placeholder — semua data dikosongkan.
/// Isi dengan data nyata dari provider saat backend siap.
class MockData {
  MockData._();

  /// Daftar anak — kosong, diisi dari provider
  static final List<ChildModel> children = [];

  /// Riwayat pertumbuhan — kosong, diisi dari provider
  static final List<GrowthDataModel> growthRecords = [];

  /// Hasil KPSP terakhir — null, diisi dari provider
  static KpspResultModel? kpspResult;

  // Admin stats — default 0
  static const int totalChildren = 0;
  static const int gizibaik     = 0;
  static const int giziKurang   = 0;
  static const int giziBuruk    = 0;
}
