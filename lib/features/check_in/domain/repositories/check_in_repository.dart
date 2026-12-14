import '../entities/check_in.dart';
import '../entities/location_fix.dart';

abstract interface class CheckInRepository {
  Future<LocationFix> currentPosition();

  Future<void> save(CheckInRecord record);

  Stream<List<CheckInRecord>> history(String userId);
}
