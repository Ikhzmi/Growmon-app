import '../../../../core/utils/kpsp_engine.dart';
import '../../../../shared/models/kpsp_result_model.dart';

/// Interface KPSP Repository
abstract class KpspRepository {
  /// Ambil pertanyaan KPSP untuk usia tertentu (sync — dari in-memory engine)
  List<KpspQuestion> getQuestions(int ageMonths);

  /// Simpan hasil evaluasi KPSP ke Firestore + invalidate cache
  Future<String> saveResult({
    required String parentUid,
    required KpspResultModel result,
  });

  /// Ambil hasil KPSP terakhir untuk satu anak
  Future<KpspResultModel?> getLatestResult({
    required String parentUid,
    required String childId,
  });

  /// Ambil semua riwayat KPSP satu anak
  Future<List<KpspResultModel>> getResultHistory({
    required String parentUid,
    required String childId,
  });
}
