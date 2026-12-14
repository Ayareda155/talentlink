import 'package:equatable/equatable.dart';

/// A TalentLink account. Deliberately free of Firebase types.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.biometricsEnabled = false,
  });

  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool biometricsEnabled;

  String get firstName {
    final name = displayName?.trim();
    if (name == null || name.isEmpty) return email.split('@').first;
    return name.split(' ').first;
  }

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    bool? biometricsEnabled,
  }) =>
      AppUser(
        id: id,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      );

  @override
  List<Object?> get props => [id, email, displayName, photoUrl, biometricsEnabled];
}
