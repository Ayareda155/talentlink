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
    this.imageAsset,
  });

  final String id;
  final String title;
  final String trainer;
  final String venueName;
  final GeoCoordinate location;
  final DateTime startsAt;
  final DateTime endsAt;
  final double radiusMeters;

  /// Bundled cover image for the event card. Free-licensed pictures live in
  /// assets/images and are credited in CREDITS.md.
  final String? imageAsset;

  bool get isOpen => isOpenAt(DateTime.now());

  /// Whether check-in is inside the window for a given moment.
  bool isOpenAt(DateTime moment) =>
      moment.isAfter(startsAt.subtract(AppConfig.checkInOpensBefore)) &&
      moment.isBefore(startsAt.add(AppConfig.checkInClosesAfter));

  @override
  List<Object?> get props => [
        id,
        title,
        trainer,
        venueName,
        location,
        startsAt,
        endsAt,
        radiusMeters,
        imageAsset,
      ];
}
