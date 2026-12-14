import '../../../../core/utils/geo.dart';

/// A position reading plus whether it is a real device fix or an approximate
/// stand-in used when the device will not give us one.
class LocationFix {
  const LocationFix({
    required this.coordinate,
    this.approximate = false,
    this.note,
  });

  final GeoCoordinate coordinate;
  final bool approximate;
  final String? note;
}
