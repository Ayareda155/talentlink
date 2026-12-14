import '../../../../core/error/failure.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/location_fix.dart';
import 'geolocator_location_data_source.dart';
import 'location_data_source.dart';

/// Demo-mode position: asks the device for a real fix (the browser asks for
/// permission on the web) and, when it is refused or unavailable, falls back
/// to a fixed point near the Cairo hub and says so instead of failing.
class DemoLocationDataSource implements LocationDataSource {
  const DemoLocationDataSource({
    this.fallback = const GeoCoordinate(29.9605, 31.2571),
  });

  final GeoCoordinate fallback;

  @override
  Future<LocationFix> currentPosition() async {
    try {
      return await const GeolocatorLocationDataSource().currentPosition();
    } on Failure catch (failure) {
      return LocationFix(
        coordinate: fallback,
        approximate: true,
        note: '${failure.message} Showing an approximate position near the venue for now.',
      );
    } catch (_) {
      return LocationFix(
        coordinate: fallback,
        approximate: true,
        note: 'We could not read your GPS here. Showing an approximate position near the venue for now.',
      );
    }
  }
}
