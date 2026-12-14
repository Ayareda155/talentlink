import '../../../../core/utils/geo.dart';
import '../entities/check_in.dart';

abstract interface class CheckInRepository {
  Future<GeoCoordinate> currentPosition();

  Future<void> save(CheckInRecord record);

  Stream<List<CheckInRecord>> history(String userId);
}
