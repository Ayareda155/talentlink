import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/entities/biometric_capability.dart';

enum AuthStatus { unknown, signedOut, signingIn, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.errorMessage,
    this.biometrics = const BiometricCapability.checking(),
  });

  final AuthStatus status;
  final AppUser? user;
  final String? errorMessage;
  final BiometricCapability biometrics;

  bool get isBusy => status == AuthStatus.signingIn;

  bool get canUseBiometrics => biometrics.isAvailable;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    String? errorMessage,
    BiometricCapability? biometrics,
    bool clearUser = false,
    bool clearError = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        user: clearUser ? null : (user ?? this.user),
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        biometrics: biometrics ?? this.biometrics,
      );

  @override
  List<Object?> get props => [status, user, errorMessage, biometrics];
}
