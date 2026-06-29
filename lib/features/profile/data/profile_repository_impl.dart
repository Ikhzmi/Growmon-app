import 'package:firebase_auth/firebase_auth.dart';
import '../domain/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirebaseAuth _auth;

  ProfileRepositoryImpl({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  @override
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  @override
  Future<void> verifyBeforeUpdateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-user', message: 'No user logged in');
    await user.verifyBeforeUpdateEmail(newEmail);
  }

  @override
  Future<void> reauthenticateWithCredential(EmailAuthCredential credential) async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-user', message: 'No user logged in');
    await user.reauthenticateWithCredential(credential);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-user', message: 'No user logged in');
    await user.sendEmailVerification();
  }

  @override
  Future<void> applyActionCode(String code) async {
    await _auth.applyActionCode(code);
  }

  @override
  Future<void> checkActionCode(String code) async {
    await _auth.checkActionCode(code);
  }

  @override
  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }
}