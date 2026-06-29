import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Singleton accessor untuk Firebase services
class FirebaseService {
  FirebaseService._();

  static FirebaseService? _instance;
  static FirebaseService get instance => _instance ??= FirebaseService._();

  /// Firebase Authentication instance
  FirebaseAuth get auth => FirebaseAuth.instance;

  /// Firestore Database instance
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  /// Current authenticated user (nullable jika belum login)
  User? get currentUser => auth.currentUser;

  /// Stream perubahan state login/logout
  Stream<User?> get authStateChanges => auth.authStateChanges();

  /// Timestamp server Firestore (gunakan ini untuk konsistensi waktu)
  FieldValue get serverTimestamp => FieldValue.serverTimestamp();
}
