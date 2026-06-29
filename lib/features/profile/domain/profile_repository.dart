import 'package:firebase_auth/firebase_auth.dart';

abstract class ProfileRepository {
  String? getCurrentUserEmail();
  Future<void> verifyBeforeUpdateEmail(String newEmail);
  Future<void> reauthenticateWithCredential(EmailAuthCredential credential);
  Future<void> sendEmailVerification();
  Future<void> applyActionCode(String code);
  Future<void> checkActionCode(String code);
  Future<void> reloadCurrentUser();
}