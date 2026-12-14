/// Error types the domain layer understands. Data sources translate
/// platform exceptions into these so the UI never sees a Firebase or
/// geolocator exception directly.
enum FailureKind {
  invalidCredentials,
  weakPassword,
  emailAlreadyInUse,
  network,
  permissionDenied,
  permissionPermanentlyDenied,
  serviceDisabled,
  notFound,
  unknown,
}

class Failure implements Exception {
  const Failure(this.kind, this.message);

  final FailureKind kind;
  final String message;

  factory Failure.invalidCredentials() => const Failure(
        FailureKind.invalidCredentials,
        'That email and password do not match an account.',
      );

  factory Failure.network() => const Failure(
        FailureKind.network,
        'We could not reach the server. Check your connection and try again.',
      );

  factory Failure.permissionDenied(String what) => Failure(
        FailureKind.permissionDenied,
        '$what permission is off. You can allow it in your device settings.',
      );

  factory Failure.unknown([String? detail]) => Failure(
        FailureKind.unknown,
        detail ?? 'Something went wrong. Please try again.',
      );

  @override
  String toString() => 'Failure($kind): $message';
}
