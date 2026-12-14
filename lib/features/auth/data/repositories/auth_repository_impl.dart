import 'dart:typed_data';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/biometric_capability.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._dataSource);

  final AuthDataSource _dataSource;

  @override
  Stream<AppUser?> authStateChanges() => _dataSource.authStateChanges();

  @override
  Future<AppUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _dataSource.signInWithEmail(email, password);
    } on Failure {
      rethrow;
    } catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    try {
      return await _dataSource.signUpWithEmail(
        displayName: displayName,
        email: email,
        password: password,
      );
    } on Failure {
      rethrow;
    } catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<BiometricCapability> canUseBiometrics() async {
    try {
      return await _dataSource.canUseBiometrics();
    } catch (_) {
      return const BiometricCapability(
        BiometricStatus.unavailableDevice,
        'Face ID or fingerprint is not available on this device.',
      );
    }
  }

  @override
  Future<AppUser> signInWithBiometrics() async {
    try {
      return await _dataSource.signInWithBiometrics();
    } on Failure {
      rethrow;
    } catch (_) {
      throw const Failure(
        FailureKind.invalidCredentials,
        'Biometric sign-in is not available for this account yet.',
      );
    }
  }

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  }) =>
      _dataSource.updateProfile(
        displayName: displayName,
        photoPath: photoPath,
        photoBytes: photoBytes,
      );

  Failure _translate(Object error) {
    final text = error.toString();
    if (text.contains('invalid-credential') ||
        text.contains('wrong-password') ||
        text.contains('user-not-found')) {
      return Failure.invalidCredentials();
    }
    if (text.contains('email-already-in-use')) {
      return const Failure(
        FailureKind.emailAlreadyInUse,
        'That email already has an account. Sign in instead.',
      );
    }
    if (text.contains('weak-password')) {
      return const Failure(FailureKind.weakPassword, 'Choose a stronger password.');
    }
    if (text.contains('network')) return Failure.network();
    return Failure.unknown();
  }
}
