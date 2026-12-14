import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/geo.dart';
import 'location_data_source.dart';

class GeolocatorLocationDataSource implements LocationDataSource {
  const GeolocatorLocationDataSource();

  @override
  Future<GeoCoordinate> currentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const Failure(
        FailureKind.permissionDenied,
        'Location services are off. Turn them on to check in at the venue.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      throw const Failure(
        FailureKind.permissionPermanentlyDenied,
        'Location is blocked for TalentLink. Enable it in system settings to check in.',
      );
    }
    if (permission == LocationPermission.denied) {
      throw Failure.permissionDenied('Location');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return GeoCoordinate(position.latitude, position.longitude);
  }
}
