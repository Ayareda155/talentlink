import 'dart:typed_data';

import 'package:equatable/equatable.dart';

/// A TalentLink account. Deliberately free of Firebase types.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.photoBytes,
    this.biometricsEnabled = false,
  });

  final String id;
  final String email;
  final String? displayName;

  /// Remote photo location once a storage backend is connected.
  final String? photoUrl;

  /// Locally picked photo, kept as bytes so it renders on every platform
  /// including the web, where a picked file has no readable file path.
  final Uint8List? photoBytes;

  final bool biometricsEnabled;

  String get firstName {
    final name = displayName?.trim();
    if (name == null || name.isEmpty) return email.split('@').first;
    return name.split(' ').first;
  }

  bool get hasPhoto => photoBytes != null && photoBytes!.isNotEmpty;

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    Uint8List? photoBytes,
    bool? biometricsEnabled,
  }) =>
      AppUser(
        id: id,
        email: email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
        photoBytes: photoBytes ?? this.photoBytes,
        biometricsEnabled: biometricsEnabled ?? this.biometricsEnabled,
      );

  @override
  List<Object?> get props =>
      [id, email, displayName, photoUrl, photoBytes, biometricsEnabled];
}
