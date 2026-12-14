import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required WatchAuthState watchAuthState,
    required SignInWithEmail signInWithEmail,
    required SignUpWithEmail signUpWithEmail,
    required SignInWithBiometrics signInWithBiometrics,
    required CanUseBiometrics canUseBiometrics,
    required SignOut signOut,
    required UpdateProfile updateProfile,
  })  : _watchAuthState = watchAuthState,
        _signInWithEmail = signInWithEmail,
        _signUpWithEmail = signUpWithEmail,
        _signInWithBiometrics = signInWithBiometrics,
        _canUseBiometrics = canUseBiometrics,
        _signOut = signOut,
        _updateProfile = updateProfile,
        super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignInSubmitted>(_onSignInSubmitted);
    on<AuthSignUpSubmitted>(_onSignUpSubmitted);
    on<AuthBiometricRequested>(_onBiometricRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthProfilePhotoChanged>(_onPhotoChanged);
    on<AuthErrorDismissed>((event, emit) => emit(state.copyWith(clearError: true)));
  }

  final WatchAuthState _watchAuthState;
  final SignInWithEmail _signInWithEmail;
  final SignUpWithEmail _signUpWithEmail;
  final SignInWithBiometrics _signInWithBiometrics;
  final CanUseBiometrics _canUseBiometrics;
  final SignOut _signOut;
  final UpdateProfile _updateProfile;
  StreamSubscription<AppUser?>? _subscription;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final biometrics = await _canUseBiometrics();
    emit(state.copyWith(biometrics: biometrics));
    await _subscription?.cancel();
    _subscription = _watchAuthState().listen(
      (user) => add(AuthUserChanged(user)),
    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    final user = event.user as AppUser?;
    if (user == null) {
      emit(state.copyWith(status: AuthStatus.signedOut, clearUser: true));
    } else {
      emit(state.copyWith(status: AuthStatus.signedIn, user: user, clearError: true));
    }
  }

  Future<void> _onSignInSubmitted(
    AuthSignInSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.signingIn, clearError: true));
    try {
      final user = await _signInWithEmail(event.email, event.password);
      emit(state.copyWith(status: AuthStatus.signedIn, user: user));
    } on Failure catch (failure) {
      emit(state.copyWith(status: AuthStatus.signedOut, errorMessage: failure.message));
    } catch (_) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        errorMessage: 'Sign-in failed. Please try again.',
      ));
    }
  }

  Future<void> _onSignUpSubmitted(
    AuthSignUpSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.signingIn, clearError: true));
    try {
      final user = await _signUpWithEmail(event.name, event.email, event.password);
      emit(state.copyWith(status: AuthStatus.signedIn, user: user));
    } on Failure catch (failure) {
      emit(state.copyWith(status: AuthStatus.signedOut, errorMessage: failure.message));
    } catch (_) {
      emit(state.copyWith(
        status: AuthStatus.signedOut,
        errorMessage: 'We could not create the account. Please try again.',
      ));
    }
  }

  Future<void> _onBiometricRequested(
    AuthBiometricRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.signingIn, clearError: true));
    try {
      final user = await _signInWithBiometrics();
      emit(state.copyWith(status: AuthStatus.signedIn, user: user));
    } on Failure catch (failure) {
      emit(state.copyWith(status: AuthStatus.signedOut, errorMessage: failure.message));
    }
  }

  Future<void> _onPhotoChanged(
    AuthProfilePhotoChanged event,
    Emitter<AuthState> emit,
  ) async {
    final current = state.user;
    if (current != null) {
      // Show the picked photo straight away, then persist it.
      emit(state.copyWith(
        user: current.copyWith(photoBytes: event.photoBytes),
        clearError: true,
      ));
    }
    try {
      final user = await _updateProfile(photoBytes: event.photoBytes);
      emit(state.copyWith(user: user, clearError: true));
    } catch (_) {
      emit(state.copyWith(errorMessage: 'We could not save that photo. Try again.'));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _signOut();
    emit(state.copyWith(status: AuthStatus.signedOut, clearUser: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
