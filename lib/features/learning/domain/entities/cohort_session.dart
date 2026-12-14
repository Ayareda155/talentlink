import 'package:equatable/equatable.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/geo.dart';

/// An in-person employer cohort event attendees check into with GPS.
class CohortSession extends Equatable {
  const CohortSession({
    required this.id,
    required this.title,
    required this.trainer,
    required this.venueName,
    required this.location,
    required this.startsAt,
    required this.endsAt,
    this.radiusMeters = AppConfig.defaultCheckInRadiusMeters,
  });

  final String id;
  final String title;
  final String trainer;
  final String venueName;
  final GeoCoordinate location;
  final DateTime startsAt;
  final DateTime endsAt;
  final double radiusMeters;

  bool get isOpen {
    final now = DateTime.now();
    return now.isAfter(startsAt.subtract(AppConfig.checkInOpensBefore)) &&
        now.isBefore(startsAt.add(AppConfig.checkInClosesAfter));
  }

  @override
  List<Object?> get props =>
      [id, title, trainer, venueName, location, startsAt, endsAt, radiusMeters];
}
