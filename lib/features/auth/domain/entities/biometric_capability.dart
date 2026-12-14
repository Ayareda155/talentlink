import 'package:equatable/equatable.dart';

/// Why Face ID / fingerprint sign-in can or cannot be offered right now.
enum BiometricStatus {
  /// Sensor present, enrolled, and a previous session exists.
  available,

  /// The device supports biometrics but the user has to sign in with a
  /// password once so a session exists to unlock.
  firstSignInNeeded,

  /// Web build: browsers cannot reach the device's biometric sensor.
  unsupportedBrowser,

  /// No sensor, nothing enrolled, or the plugin is missing.
  unavailableDevice,
}

/// Result of asking the device whether biometric sign-in is possible, plus
/// the sentence the UI shows the user. Explaining the reason is the point: a
/// hidden button looks like a broken feature.
class BiometricCapability extends Equatable {
  const BiometricCapability(this.status, this.message);

  const BiometricCapability.available()
      : status = BiometricStatus.available,
        message = 'Face ID or fingerprint is ready on this device.';

  const BiometricCapability.checking()
      : status = BiometricStatus.firstSignInNeeded,
        message = 'Checking this device for Face ID or fingerprint…';

  final BiometricStatus status;
  final String message;

  bool get isAvailable => status == BiometricStatus.available;

  @override
  List<Object?> get props => [status, message];
}
