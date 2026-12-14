import '../../../../core/utils/geo.dart';
import 'location_data_source.dart';

/// Fixed coordinate near the Cairo venue so the demo can exercise both the
/// accepted and rejected paths without a device.
class DemoLocationDataSource implements LocationDataSource {
  const DemoLocationDataSource({
    this.coordinate = const GeoCoordinate(29.9605, 31.2571),
  });

  final GeoCoordinate coordinate;

  @override
  Future<GeoCoordinate> currentPosition() async => coordinate;
}
