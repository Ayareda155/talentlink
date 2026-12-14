import '../../domain/entities/location_fix.dart';

abstract interface class LocationDataSource {
  Future<LocationFix> currentPosition();
}
