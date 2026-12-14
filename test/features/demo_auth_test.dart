import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talentlink/features/auth/data/datasources/demo_auth_data_source.dart';
import 'package:talentlink/features/auth/data/datasources/demo_store.dart';
import 'package:talentlink/features/auth/domain/entities/biometric_capability.dart';

Future<DemoAuthDataSource> _dataSource({bool keepStore = true}) async {
  SharedPreferences.setMockInitialValues({});
  final store = keepStore ? await DemoStore.open() : null;
  return DemoAuthDataSource(store: store);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates a new account and signs it in', () async {
    final data = await _dataSource();

    final user = await data.signUpWithEmail(
      displayName: 'Mona Adel',
      email: 'mona@globaltech.example',
      password: 'Talent123',
    );

    expect(user.email, 'mona@globaltech.example');
    expect(user.displayName, 'Mona Adel');
  });

  test('a created account can sign in again later', () async {
    final data = await _dataSource();
    await data.signUpWithEmail(
      displayName: 'Mona Adel',
      email: 'mona@globaltech.example',
      password: 'Talent123',
    );
    await data.signOut();

    final again = await data.signInWithEmail('mona@globaltech.example', 'Talent123');
    expect(again.displayName, 'Mona Adel');
  });

  test('refuses to create the same account twice', () async {
    final data = await _dataSource();
    await data.signUpWithEmail(
      displayName: 'Mona Adel',
      email: 'mona@globaltech.example',
      password: 'Talent123',
    );

    expect(
      () => data.signUpWithEmail(
        displayName: 'Someone Else',
        email: 'mona@globaltech.example',
        password: 'Talent123',
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('keeps the picked photo with the account', () async {
    final data = await _dataSource();
    await data.signInWithEmail('aya@globaltech.example', 'Talent123');
    final bytes = Uint8List.fromList(List<int>.generate(64, (i) => i));

    final updated = await data.updateProfile(photoBytes: bytes);

    expect(updated.photoBytes, isNotNull);
    expect(updated.photoBytes!.length, 64);
  });

  test('biometrics ask for a password sign-in before they are offered', () async {
    final data = await _dataSource();

    final capability = await data.canUseBiometrics();

    expect(capability.status, BiometricStatus.firstSignInNeeded);
    expect(capability.message, contains('password'));
  });
}
