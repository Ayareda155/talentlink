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

  static String clock(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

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
      final minutes = opensAt.difference(now).inMinutes;
      final wait = minutes >= 60
          ? '${(minutes / 60).floor()} h ${minutes % 60} min'
          : '$minutes min';
      return CheckInDecision.rejected(
        CheckInRejection.tooEarly,
        distance,
        'Check-in has not opened yet. It opens at ${clock(opensAt)}, '
        '${opensBefore.inMinutes} minutes before the session starts (in about $wait).',
      );
    }
    if (now.isAfter(closesAt)) {
      return CheckInDecision.rejected(
        CheckInRejection.tooLate,
        distance,
        'Check-in closed at ${clock(closesAt)}, ${closesAfter.inMinutes} minutes '
        'after the session started.',
      );
    }
    if (distance > session.radiusMeters) {
      final rounded = distance.round();
      final readable = rounded >= 1000
          ? '${(rounded / 1000).toStringAsFixed(1)} km'
          : '$rounded m';
      return CheckInDecision.rejected(
        CheckInRejection.tooFar,
        distance,
        'You are $readable from the venue. Move within '
        '${session.radiusMeters.round()} m to check in.',
      );
    }
    return CheckInDecision.allowed(distance);
  }
}
