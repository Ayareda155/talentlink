import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/utils/geo.dart';
import '../../domain/entities/check_in.dart';

/// Check-ins are written to `check_ins/{eventId}_{uid}` so a duplicate write
/// is impossible and the employer can query attendance per event.
class FirestoreCheckInDataSource {
  FirestoreCheckInDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('check_ins');

  Future<void> save(CheckInRecord record) async {
    try {
      await _collection.doc('${record.eventId}_${record.userId}').set({
        'event_id': record.eventId,
        'user_id': record.userId,
        'latitude': record.position.latitude,
        'longitude': record.position.longitude,
        'distance_meters': record.distanceMeters,
        'checked_in_at': record.checkedInAt.toIso8601String(),
      });
    } catch (_) {
      throw Failure.network();
    }
  }

  Stream<List<CheckInRecord>> history(String userId) {
    return _collection.where('user_id', isEqualTo: userId).snapshots().map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            return CheckInRecord(
              eventId: data['event_id'] as String,
              userId: data['user_id'] as String,
              position: GeoCoordinate(
                (data['latitude'] as num).toDouble(),
                (data['longitude'] as num).toDouble(),
              ),
              distanceMeters: (data['distance_meters'] as num).toDouble(),
              checkedInAt: DateTime.parse(data['checked_in_at'] as String),
            );
          }).toList(),
        );
  }
}
