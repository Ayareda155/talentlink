import 'dart:typed_data';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/biometric_capability.dart';

/// Contract both the Firebase and the demo auth backends implement.
abstract interface class AuthDataSource {
  Stream<AppUser?> authStateChanges();

  Future<AppUser> signInWithEmail(String email, String password);

  Future<AppUser> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Whether biometric sign-in can be offered, and the reason when it cannot.
  Future<BiometricCapability> canUseBiometrics();

  Future<AppUser> signInWithBiometrics();

  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  });
}
