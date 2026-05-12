import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/firebase/firestore_schema.dart';
import '../../../../shared/models/child_model.dart';
import '../../../../shared/models/parent_model.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';

// ─── Repository Provider ─────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

// ─── Auth State — Stream login/logout ────────────────────────
/// ✅ Siap (Sprint 1)
/// Dev B: watch ini untuk redirect ke login/home
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// ─── Current User Profile ─────────────────────────────────────
/// ✅ Siap (Sprint 1)
/// Dev B: watch ini untuk data profil ibu yang login
final currentUserProvider = FutureProvider<ParentModel?>((ref) async {
  // Watch auth state — re-fetch saat login/logout
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return ref.watch(authRepositoryProvider).getCurrentUserProfile();
    },
    loading: () async => null,
    error: (_, __) async => null,
  );
});

// ─── Children Provider — List anak dari akun aktif ───────────
/// ✅ Siap (Sprint 1)
/// Dev B: watch ini untuk daftar anak di dashboard
final childrenProvider = StreamProvider.autoDispose<List<ChildModel>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return const Stream.empty();
      return FirebaseFirestore.instance
          .collection(AppConstants.colUsers)
          .doc(user.uid)
          .collection(AppConstants.colChildren)
          .orderBy(FirestoreSchema.fCreatedAt, descending: false)
          .snapshots()
          .map((snap) => snap.docs
              .where((doc) {
                final data = doc.data();
                return (data['deleted'] as bool?) != true;
              })
              .map(ChildModel.fromDoc)
              .toList());
    },
    loading: () => const Stream.empty(),
    error: (_, __) => const Stream.empty(),
  );
});

// ─── Selected Child — Anak yang sedang aktif/dipilih ─────────
/// ✅ Siap (Sprint 1)
/// Dev B: watch ini + gunakan notifier untuk ganti anak aktif
final selectedChildProvider = StateProvider<String?>((ref) => null);

// ─── Auth Notifier — Actions ──────────────────────────────────

class AuthNotifier extends StateNotifier<AsyncValue<void>> {
  AuthNotifier(this._repo) : super(const AsyncValue.data(null));

  final AuthRepository _repo;

  /// Register akun baru
  Future<bool> register({
    required String email,
    required String password,
    required String phone,
    required String fullName,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.register(
        email: email,
        password: password,
        phone: phone,
        fullName: fullName,
      );
      state = const AsyncValue.data(null);
      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(
        AuthException('Terjadi kesalahan tidak terduga.'),
        StackTrace.current,
      );
      return false;
    }
  }

  /// Login dengan email atau nomor HP
  Future<bool> login({
    required String emailOrPhone,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repo.login(emailOrPhone: emailOrPhone, password: password);
      state = const AsyncValue.data(null);
      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(
        AuthException('Login gagal. Coba lagi.'),
        StackTrace.current,
      );
      return false;
    }
  }

  /// Reset password
  Future<bool> resetPassword(String email) async {
    state = const AsyncValue.loading();
    try {
      await _repo.resetPassword(email);
      state = const AsyncValue.data(null);
      return true;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    }
  }

  /// Logout
  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _repo.logout();
      state = const AsyncValue.data(null);
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Delete account - hapus semua data user dan anak
  Future<void> deleteAccount() async {
    state = const AsyncValue.loading();
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw AuthException('User tidak ditemukan');

      final uid = user.uid;
      final db = FirebaseFirestore.instance;

      // 1. Hapus semua data anak
      final childrenSnapshot =
          await db
              .collection(AppConstants.colUsers)
              .doc(uid)
              .collection(AppConstants.colChildren)
              .get();

      for (final childDoc in childrenSnapshot.docs) {
        // Hapus growth records
        final growthSnapshot =
            await childDoc.reference.collection('growth_records').get();
        for (final growthDoc in growthSnapshot.docs) {
          await growthDoc.reference.delete();
        }

        // Hapus KPSP results
        final kpspSnapshot =
            await childDoc.reference.collection('kpsp_results').get();
        for (final kpspDoc in kpspSnapshot.docs) {
          await kpspDoc.reference.delete();
        }

        // Hapus child document
        await childDoc.reference.delete();
      }

      // 2. Hapus user document
      await db.collection(AppConstants.colUsers).doc(uid).delete();

      // 3. Hapus Firebase Auth account
      await user.delete();

      state = const AsyncValue.data(null);
    } on FirebaseAuthException catch (e) {
      final errorMessage = _getFirebaseAuthErrorMessage(e);
      state = AsyncValue.error(AuthException(errorMessage), StackTrace.current);
      rethrow;
    } on FirebaseException catch (e) {
      final errorMessage = _getFirebaseErrorMessage(e);
      state = AsyncValue.error(AuthException(errorMessage), StackTrace.current);
      rethrow;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      rethrow;
    } catch (e) {
      state = AsyncValue.error(
        AuthException('Gagal menghapus akun'),
        StackTrace.current,
      );
      rethrow;
    }
  }

  String _getFirebaseErrorMessage(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Tidak memiliki izin untuk menghapus data. Pastikan Anda login dengan akun yang benar.';
      case 'unavailable':
        return 'Layanan tidak tersedia. Silakan coba lagi nanti.';
      case 'deadline-exceeded':
        return 'Permintaan timeout. Silakan coba lagi.';
      default:
        return 'Gagal menghapus data: ${e.message}';
    }
  }

  String _getFirebaseAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'requires-recent-login':
        return 'Untuk keamanan, silakan login ulang sebelum menghapus akun.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'invalid-user-token':
        return 'Sesi login tidak valid. Silakan login ulang.';
      case 'user-token-expired':
        return 'Sesi login telah habis. Silakan login ulang.';
      default:
        return 'Gagal menghapus akun: ${e.message}';
    }
  }

  /// Sign in dengan Google
  Future<bool> signInWithGoogle() async {
    state = const AsyncValue.loading();
    try {
      final user = await _repo.signInWithGoogle();
      state = const AsyncValue.data(null);
      return user != null;
    } on AppException catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
      return false;
    } catch (e) {
      state = AsyncValue.error(
        AuthException('Google Sign In gagal'),
        StackTrace.current,
      );
      return false;
    }
  }
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<void>>((ref) {
      return AuthNotifier(ref.watch(authRepositoryProvider));
    });

// ─── Normal Range Provider ────────────────────────────────────
/// ✅ Siap (Sprint 2)
/// Dev B: watch normalRangeProvider((ageMonths: 12, gender: 'L')) di form input
final normalRangeProvider = FutureProvider.family<
  Map<String, dynamic>?,
  ({int ageMonths, String gender})
>((ref, params) async {
  // Gunakan ZScoreCalculator yang sudah di-init di main.dart
  // Return null jika data belum tersedia
  return {
    'ageMonths': params.ageMonths,
    'gender': params.gender,
    // ZScoreCalculator.instance.getNormalRange(params.ageMonths, params.gender)
    // dipanggil langsung dari UI — diisi di Sprint 2
  };
});
