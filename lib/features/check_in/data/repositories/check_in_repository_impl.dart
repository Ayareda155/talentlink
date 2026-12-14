import '../../../../core/utils/geo.dart';
import '../../domain/entities/check_in.dart';
import '../../domain/repositories/check_in_repository.dart';
import '../datasources/demo_check_in_data_source.dart';
import '../datasources/firestore_check_in_data_source.dart';
import '../datasources/location_data_source.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  CheckInRepositoryImpl({
    required LocationDataSource location,
    this.firestore,
    this.demo,
  }) : _location = location;

  final LocationDataSource _location;
  final FirestoreCheckInDataSource? firestore;
  final DemoCheckInDataSource? demo;

  @override
  Future<GeoCoordinate> currentPosition() => _location.currentPosition();

  @override
  Future<void> save(CheckInRecord record) async {
    final remote = firestore;
    if (remote != null) {
      await remote.save(record);
      return;
    }
    await demo!.save(record);
  }

  @override
  Stream<List<CheckInRecord>> history(String userId) {
    final remote = firestore;
    if (remote != null) return remote.history(userId);
    return demo!.history(userId);
  }
}
