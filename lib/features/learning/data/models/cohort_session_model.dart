import '../../../../core/utils/geo.dart';
import '../../domain/entities/cohort_session.dart';

/// Maps the REST catalogue payload into the domain entity with a factory
/// constructor, so JSON shape changes never leak past the data layer.
class CohortSessionModel {
  const CohortSessionModel({
    required this.id,
    required this.title,
    required this.trainer,
    required this.venueName,
    required this.latitude,
    required this.longitude,
    required this.startsAt,
    required this.endsAt,
    required this.radiusMeters,
    this.imageAsset,
  });

  final String id;
  final String title;
  final String trainer;
  final String venueName;
  final double latitude;
  final double longitude;
  final DateTime startsAt;
  final DateTime endsAt;
  final double radiusMeters;
  final String? imageAsset;

  factory CohortSessionModel.fromJson(Map<String, dynamic> json) {
    return CohortSessionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      trainer: (json['trainer'] as String?) ?? 'GlobalTech faculty',
      venueName: json['venue'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      startsAt: DateTime.parse(json['starts_at'] as String),
      endsAt: DateTime.parse(json['ends_at'] as String),
      radiusMeters: (json['radius_meters'] as num?)?.toDouble() ?? 150,
      imageAsset: json['image'] as String?,
    );
  }

  CohortSession toEntity() => CohortSession(
        id: id,
        title: title,
        trainer: trainer,
        venueName: venueName,
        location: GeoCoordinate(latitude, longitude),
        startsAt: startsAt,
        endsAt: endsAt,
        radiusMeters: radiusMeters,
        imageAsset: imageAsset,
      );
}
