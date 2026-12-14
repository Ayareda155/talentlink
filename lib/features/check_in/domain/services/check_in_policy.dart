import '../../../../core/config/app_config.dart';
import '../../../../core/utils/geo.dart';
import '../../../learning/domain/entities/cohort_session.dart';
import '../entities/check_in.dart';

/// Pure business rules for physical attendance. No plugins, no Firebase, so it
/// is fully unit tested.
class CheckInPolicy {
  const CheckInPolicy({
    this.opensBefore = AppConfig.checkInOpensBefore,
    this.closesAfter = AppConfig.checkInClosesAfter,
  });

  final Duration opensBefore;
  final Duration closesAfter;

  CheckInDecision evaluate({
    required CohortSession session,
    required GeoCoordinate position,
    required DateTime now,
    required bool alreadyCheckedIn,
  }) {
    if (alreadyCheckedIn) {
      return CheckInDecision.rejected(
        CheckInRejection.alreadyCheckedIn,
        0,
        'You are already checked in for this session.',
      );
    }

    final distance = position.distanceTo(session.location);
    final opensAt = session.startsAt.subtract(opensBefore);
    final closesAt = session.startsAt.add(closesAfter);

    if (now.isBefore(opensAt)) {
      return CheckInDecision.rejected(
        CheckInRejection.tooEarly,
        distance,
        'Check-in opens 30 minutes before the session starts.',
      );
    }
    if (now.isAfter(closesAt)) {
      return CheckInDecision.rejected(
        CheckInRejection.tooLate,
        distance,
        'Check-in closed 30 minutes after the session started.',
      );
    }
    if (distance > session.radiusMeters) {
      final rounded = distance.round();
      return CheckInDecision.rejected(
        CheckInRejection.tooFar,
        distance,
        'You are $rounded m from the venue. Move within '
        '${session.radiusMeters.round()} m to check in.',
      );
    }
    return CheckInDecision.allowed(distance);
  }
}
