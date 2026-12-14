import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../../domain/entities/app_user.dart';
import '../../domain/entities/biometric_capability.dart';
import 'auth_data_source.dart';
import 'demo_store.dart';

/// Offline account store used when no Firebase project is configured, so the
/// app can be demonstrated end to end without credentials. Accounts, the
/// picked photo and the last session are kept in [DemoStore] so a refresh in
/// the browser does not lose them.
class DemoAuthDataSource implements AuthDataSource {
  DemoAuthDataSource({DemoStore? store, this.seedEmail = 'aya@globaltech.example'})
      : _store = store {
    final saved = _store?.accounts();
    if (saved != null) _accounts.addAll(saved);
    if (!_accounts.containsKey(seedEmail)) {
      _accounts[seedEmail] = const DemoAccount(
        password: demoPassword,
        displayName: 'Aya Reda',
      );
    }
    final session = _store?.sessionEmail();
    if (session != null && _accounts.containsKey(session)) {
      _current = _userFor(session);
    }
  }

  /// Demo password that matches the seeded account.
  static const String demoPassword = 'Talent123';

  final DemoStore? _store;
  final String seedEmail;
  final Map<String, DemoAccount> _accounts = {};
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _current;

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final key = email.trim().toLowerCase();
    final account = _accounts[key];
    if (account == null || account.password != password) {
      throw Exception('invalid-credential');
    }
    return _startSession(key);
  }

  @override
  Future<AppUser> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw Exception('email-already-in-use');
    }
    _accounts[key] = DemoAccount(
      password: password,
      displayName: displayName.trim().isEmpty ? 'TalentLink learner' : displayName.trim(),
    );
    await _persistAccounts();
    return _startSession(key);
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await _store?.saveSession(null);
    _controller.add(null);
  }

  @override
  Future<BiometricCapability> canUseBiometrics() async {
    if (kIsWeb) {
      return const BiometricCapability(
        BiometricStatus.unsupportedBrowser,
        'Fingerprint and Face ID need the phone app. A browser cannot read your '
        'device sensor, so this stays off on the web demo.',
      );
    }
    if (_current == null) {
      return const BiometricCapability(
        BiometricStatus.firstSignInNeeded,
        'Sign in with your password once, then Face ID or fingerprint unlocks '
        'this device.',
      );
    }
    return const BiometricCapability.available();
  }

  @override
  Future<AppUser> signInWithBiometrics() async {
    final user = _current;
    if (user == null) {
      throw Exception('no-session');
    }
    return user;
  }

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  }) async {
    final user = _current;
    if (user == null) {
      throw Exception('no-session');
    }
    final key = user.email.toLowerCase();
    final account = _accounts[key];
    var updatedAccount = account;
    if (account != null && displayName != null && displayName.trim().isNotEmpty) {
      updatedAccount = DemoAccount(
        password: account.password,
        displayName: displayName.trim(),
      );
      _accounts[key] = updatedAccount;
      await _persistAccounts();
    }
    if (photoBytes != null && photoBytes.isNotEmpty) {
      await _store?.savePhoto(key, photoBytes);
    }
    final updated = _userFor(key, photoBytes: photoBytes);
    _current = updated;
    _controller.add(updated);
    return updated;
  }

  AppUser _userFor(String email, {Uint8List? photoBytes}) {
    final account = _accounts[email];
    return AppUser(
      id: 'demo-${email.hashCode.abs()}',
      email: email,
      displayName: account?.displayName ?? 'TalentLink learner',
      photoBytes: photoBytes ?? _store?.photo(email),
      biometricsEnabled: true,
    );
  }

  Future<AppUser> _startSession(String email) async {
    final user = _userFor(email);
    _current = user;
    await _store?.saveSession(email);
    _controller.add(user);
    return user;
  }

  Future<void> _persistAccounts() async {
    final store = _store;
    if (store == null) return;
    await store.saveAccounts(_accounts);
  }
}
