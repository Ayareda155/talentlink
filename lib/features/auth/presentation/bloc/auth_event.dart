import 'dart:typed_data';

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

class AuthSignUpSubmitted extends AuthEvent {
  const AuthSignUpSubmitted(this.name, this.email, this.password);

  final String name;
  final String email;
  final String password;

  @override
  List<Object?> get props => [name, email, password];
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
  const AuthProfilePhotoChanged(this.photoBytes);

  final Uint8List photoBytes;

  @override
  List<Object?> get props => [photoBytes];
}

class AuthErrorDismissed extends AuthEvent {
  const AuthErrorDismissed();
}
