import 'dart:typed_data';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/validators.dart';
import '../entities/app_user.dart';
import '../entities/biometric_capability.dart';
import '../repositories/auth_repository.dart';

/// Signs in with email and password after validating the input.
class SignInWithEmail {
  const SignInWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(String email, String password) {
    final emailError = Validators.email(email);
    if (emailError != null) throw Failure(FailureKind.invalidCredentials, emailError);
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      throw Failure(FailureKind.invalidCredentials, passwordError);
    }
    return _repository.signInWithEmail(email: email.trim(), password: password);
  }
}

/// Creates an account after validating name, email and password.
class SignUpWithEmail {
  const SignUpWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(String name, String email, String password) {
    final nameError = Validators.fullName(name);
    if (nameError != null) throw Failure(FailureKind.invalidCredentials, nameError);
    final emailError = Validators.email(email);
    if (emailError != null) throw Failure(FailureKind.invalidCredentials, emailError);
    final passwordError = Validators.password(password);
    if (passwordError != null) {
      throw Failure(FailureKind.invalidCredentials, passwordError);
    }
    return _repository.signUpWithEmail(
      displayName: name.trim(),
      email: email.trim(),
      password: password,
    );
  }
}

/// Uses device biometrics to restore the last session.
class SignInWithBiometrics {
  const SignInWithBiometrics(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call() => _repository.signInWithBiometrics();
}

class CanUseBiometrics {
  const CanUseBiometrics(this._repository);

  final AuthRepository _repository;

  Future<BiometricCapability> call() => _repository.canUseBiometrics();
}

class SignOut {
  const SignOut(this._repository);

  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}

class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<AppUser?> call() => _repository.authStateChanges();
}

class UpdateProfile {
  const UpdateProfile(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  }) =>
      _repository.updateProfile(
        displayName: displayName,
        photoPath: photoPath,
        photoBytes: photoBytes,
      );
}
