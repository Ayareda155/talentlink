import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/features/auth/domain/entities/app_user.dart';
import 'package:talentlink/features/auth/domain/entities/biometric_capability.dart';
import 'package:talentlink/features/auth/domain/repositories/auth_repository.dart';
import 'package:talentlink/features/auth/domain/usecases/auth_usecases.dart';
import 'package:talentlink/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:talentlink/features/auth/presentation/bloc/auth_event.dart';
import 'package:talentlink/features/auth/presentation/pages/login_page.dart';

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> authStateChanges() => const Stream<AppUser?>.empty();

  @override
  Future<BiometricCapability> canUseBiometrics() async =>
      const BiometricCapability.available();

  @override
  Future<AppUser> signInWithBiometrics() async => throw UnimplementedError();

  @override
  Future<AppUser> signInWithEmail({required String email, required String password}) async =>
      throw UnimplementedError();

  @override
  Future<AppUser> signUpWithEmail({
    required String displayName,
    required String email,
    required String password,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> updateProfile({
    String? displayName,
    String? photoPath,
    Uint8List? photoBytes,
  }) async =>
      throw UnimplementedError();
}

void main() {
  testWidgets('login screen renders for visual review', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final repository = _FakeAuthRepository();
    final bloc = AuthBloc(
      watchAuthState: WatchAuthState(repository),
      signInWithEmail: SignInWithEmail(repository),
      signUpWithEmail: SignUpWithEmail(repository),
      signInWithBiometrics: SignInWithBiometrics(repository),
      canUseBiometrics: CanUseBiometrics(repository),
      signOut: SignOut(repository),
      updateProfile: UpdateProfile(repository),
    );
    addTearDown(bloc.close);
    bloc.add(const AuthStarted());

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1B5E9B), useMaterial3: true),
        home: BlocProvider<AuthBloc>.value(value: bloc, child: const LoginPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TalentLink'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('New here? Create an account'), findsOneWidget);
    expect(find.text('Use Face ID or fingerprint'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('login_screen.png'),
    );
  });
}
