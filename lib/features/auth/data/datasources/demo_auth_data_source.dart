import 'dart:async';

import '../../domain/entities/app_user.dart';
import 'auth_data_source.dart';

/// Offline account store used when no Firebase project is configured, so the
/// app can be demonstrated end to end without credentials.
class DemoAuthDataSource implements AuthDataSource {
  DemoAuthDataSource({this.seedEmail = 'aya@globaltech.example'});

  final String seedEmail;
  final StreamController<AppUser?> _controller =
      StreamController<AppUser?>.broadcast();
  AppUser? _current;

  /// Demo password that matches the seeded account.
  static const String demoPassword = 'Talent123';

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (password != demoPassword) {
      throw Exception('invalid-credential');
    }
    final user = AppUser(
      id: 'demo-${email.hashCode.abs()}',
      email: email,
      displayName: 'Aya Reda',
      biometricsEnabled: true,
    );
    _current = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<bool> canUseBiometrics() async => _current != null;

  @override
  Future<AppUser> signInWithBiometrics() async {
    final user = _current;
    if (user == null) {
      throw Exception('no-session');
    }
    return user;
  }

  @override
  Future<AppUser> updateProfile({String? displayName, String? photoPath}) async {
    final user = _current;
    if (user == null) {
      throw Exception('no-session');
    }
    final updated = user.copyWith(displayName: displayName, photoUrl: photoPath);
    _current = updated;
    _controller.add(updated);
    return updated;
  }
}
