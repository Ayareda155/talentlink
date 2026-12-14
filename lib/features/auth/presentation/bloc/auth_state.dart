import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum AuthStatus { unknown, signedOut, signingIn, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
    this.canUseBiometrics = false,
  });

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;
  final bool canUseBiometrics;

  bool get isBusy => status == AuthStatus.signingIn;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? errorMessage,
    bool? canUseBiometrics,
    bool clearUser = false,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        canUseBiometrics: canUseBiometrics ?? this.canUseBiometrics,
      );

  @override
  List<Object?> get props => [status, user, errorMessage, canUseBiometrics];
}
