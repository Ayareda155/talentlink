import 'dart:typed_data';

import '../entities/app_user.dart';
import '../entities/biometric_capability.dart';

abstract interface class AuthRepository {
  /// Emits the signed-in user, or null after sign-out.
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  });

  /// Creates a new account and signs it in.
  Future<AppUser> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Whether biometric sign-in can be offered here, and why not when it cannot.
  Future<BiometricCapability> canUseBiometrics();

  /// Re-authenticates the last signed-in account with Face ID / fingerprint.
  Future<AppUser> signInWithBiometrics();

  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  });
}
