import '../entities/app_user.dart';

abstract interface class AuthRepository {
  /// Emits the signed-in user, or null after sign-out.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// True when the device has enrolled biometrics and the app may use them.
  Future<bool> canUseBiometrics();

  /// Re-authenticates the last signed-in account with Face ID / fingerprint.
  Future<AppUser> signInWithBiometrics();

  Future<AppUser> updateProfile({String? displayName, String? photoPath});
}
