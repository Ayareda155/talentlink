import '../../domain/entities/app_user.dart';

/// Contract both the Firebase and the demo auth backends implement.
abstract interface class AuthDataSource {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmail(String email, String password);

  Future<void> signOut();

  Future<bool> canUseBiometrics();

  Future<AppUser> signInWithBiometrics();

  Future<AppUser> updateProfile({String? displayName, String? photoPath});
}
