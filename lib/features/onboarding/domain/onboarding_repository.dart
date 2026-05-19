import '../../../shared/models/child_model.dart';
import '../../../shared/models/parent_model.dart';

/// Interface repository untuk proses onboarding
/// Mencakup: CRUD profil orang tua (3 step) dan CRUD data anak
abstract class OnboardingRepository {
  // ─── Parent Profile ──────────────────────────────────────────

  /// Simpan/update profil orang tua bertahap
  /// [step] 1-3: setiap tahap langsung save ke Firestore
  Future<void> saveParentProfile(ParentModel profile, {int step = 1});

  /// Ambil profil orang tua dari Firestore/cache
  Future<ParentModel?> getParentProfile(String uid);

  /// Cek apakah onboarding ortu sudah selesai (3 step)
  Future<bool> isParentProfileComplete(String uid);

  // ─── Child CRUD ───────────────────────────────────────────────

  /// Tambah anak baru ke Firestore
  Future<String> addChild(ChildModel child);

  /// Update data anak yang sudah ada
  Future<void> updateChild(ChildModel child);

  /// Hapus data anak secara permanen dari Firestore (hard delete)
  Future<void> deleteChild(String parentUid, String childId);

  /// Ambil list semua anak dari Firestore sebagai Stream realtime
  Stream<List<ChildModel>> watchChildren(String parentUid);

  /// Ambil data satu anak
  Future<ChildModel?> getChild(String parentUid, String childId);
}
