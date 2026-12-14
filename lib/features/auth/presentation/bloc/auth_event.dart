import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSignInSubmitted extends AuthEvent {
  const AuthSignInSubmitted(this.email, this.password);

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

class AuthBiometricRequested extends AuthEvent {
  const AuthBiometricRequested();
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthUserChanged extends AuthEvent {
  const AuthUserChanged(this.user);

  final dynamic user;

  @override
  List<Object?> get props => [user];
}

class AuthProfilePhotoChanged extends AuthEvent {
  const AuthProfilePhotoChanged(this.photoPath);

  final String photoPath;

  @override
  List<Object?> get props => [photoPath];
}

class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}
