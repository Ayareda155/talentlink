import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:local_auth/local_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/biometric_capability.dart';
import 'auth_data_source.dart';

/// Thin wrapper over Firebase Authentication. All Firebase exceptions are
/// translated into [Failure] here so the domain layer stays platform free.
class FirebaseAuthDataSource implements AuthDataSource {
  FirebaseAuthDataSource(this._auth, this._localAuth);

  final fb.FirebaseAuth _auth;
  final LocalAuthentication _localAuth;

  @override
  Stream<AppUser?> authStateChanges() =>
      _auth.authStateChanges().map((user) => user == null ? null : _map(user));

  AppUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _map(user);
  }

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return _map(credential.user!);
    } on fb.FirebaseAuthException catch (error) {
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
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user!;
      if (displayName.trim().isNotEmpty) {
        await user.updateDisplayName(displayName.trim());
        await user.reload();
      }
      return _map(_auth.currentUser ?? user);
    } on fb.FirebaseAuthException catch (error) {
      throw _translate(error);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<BiometricCapability> canUseBiometrics() async {
    if (kIsWeb) {
      return const BiometricCapability(
        BiometricStatus.unsupportedBrowser,
        'Fingerprint and Face ID need the phone app. A browser cannot read your '
        'device sensor, so this stays off on the web demo.',
      );
    }
    try {
      final supported = await _localAuth.isDeviceSupported();
      final enrolled = await _localAuth.canCheckBiometrics;
      if (!supported || !enrolled) {
        return const BiometricCapability(
          BiometricStatus.unavailableDevice,
          'This device has no Face ID or fingerprint set up yet.',
        );
      }
      if (_auth.currentUser == null) {
        return const BiometricCapability(
          BiometricStatus.firstSignInNeeded,
          'Sign in with your password once, then Face ID or fingerprint unlocks '
          'this device.',
        );
      }
      return const BiometricCapability.available();
    } catch (_) {
      return const BiometricCapability(
        BiometricStatus.unavailableDevice,
        'Face ID or fingerprint is not available on this device.',
      );
    }
  }

  /// Firebase keeps the refresh token on device, so a successful biometric
  /// check can restore the session without asking for the password again.
  @override
  Future<AppUser> signInWithBiometrics() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const Failure(
        FailureKind.invalidCredentials,
        'Sign in once with your password before using biometrics.',
      );
    }
    final ok = await _localAuth.authenticate(
      localizedReason: 'Confirm your identity to open TalentLink',
      biometricOnly: true,
    );
    if (!ok) {
      throw const Failure(FailureKind.permissionDenied, 'Biometric check was cancelled.');
    }
    return _map(user);
  }

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Failure.invalidCredentials();
    if (displayName != null) await user.updateDisplayName(displayName);
    if (photoPath != null) {
      // Storage upload is wired in the storage data source; the auth record
      // only keeps the download URL that comes back from it.
      await user.updatePhotoURL(photoPath);
    }
    await user.reload();
    return _map(_auth.currentUser ?? user);
  }

  AppUser _map(fb.User user) => AppUser(
        id: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoURL,
        biometricsEnabled: !kIsWeb &&
            (defaultTargetPlatform == TargetPlatform.android ||
                defaultTargetPlatform == TargetPlatform.iOS),
      );

  Failure _translate(fb.FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return Failure.invalidCredentials();
      case 'weak-password':
        return const Failure(FailureKind.weakPassword, 'Choose a stronger password.');
      case 'email-already-in-use':
        return const Failure(FailureKind.emailAlreadyInUse, 'That email already has an account.');
      case 'network-request-failed':
        return Failure.network();
      case 'operation-not-allowed':
        return const Failure(
          FailureKind.serviceDisabled,
          'Email sign-in is disabled for this project.',
        );
      default:
        return Failure.unknown(error.message);
    }
  }
}
