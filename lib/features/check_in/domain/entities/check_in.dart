import 'package:equatable/equatable.dart';

import '../../../../core/utils/geo.dart';

class CheckInRecord extends Equatable {
  const CheckInRecord({
    required this.eventId,
    required this.userId,
    required this.position,
    required this.distanceMeters,
    required this.checkedInAt,
  });

  final String eventId;
  final String userId;
  final GeoCoordinate position;
  final double distanceMeters;
  final DateTime checkedInAt;

  @override
  List<Object?> get props => [eventId, userId, position, distanceMeters, checkedInAt];
}

enum CheckInRejection { tooFar, tooEarly, tooLate, alreadyCheckedIn }

class CheckInDecision extends Equatable {
  const CheckInDecision._({
    required this.allowed,
    this.rejection,
    this.distanceMeters = 0,
    this.message = '',
  });

  factory CheckInDecision.allowed(double distanceMeters) => CheckInDecision._(
        allowed: true,
        distanceMeters: distanceMeters,
        message: 'You are inside the venue radius.',
      );

  factory CheckInDecision.rejected(
    CheckInRejection rejection,
    double distanceMeters,
    String message,
  ) =>
      CheckInDecision._(
        allowed: false,
        rejection: rejection,
        distanceMeters: distanceMeters,
        message: message,
      );

  final bool allowed;
  final CheckInRejection? rejection;
  final double distanceMeters;
  final String message;

  @override
  List<Object?> get props => [allowed, rejection, distanceMeters, message];
}
