import '../../../../core/utils/geo.dart';

abstract interface class LocationDataSource {
  Future<GeoCoordinate> currentPosition();
}
