import '../../../../core/utils/geo.dart';
import '../../../learning/domain/entities/cohort_session.dart';
import '../entities/check_in.dart';
import '../repositories/check_in_repository.dart';
import '../services/check_in_policy.dart';

class CheckInToSession {
  const CheckInToSession(this._repository, this._policy);

  final CheckInRepository _repository;
  final CheckInPolicy _policy;

  Future<CheckInDecision> call({
    required String userId,
    required CohortSession session,
    required bool alreadyCheckedIn,
  }) async {
    final position = await _repository.currentPosition();
    final decision = _policy.evaluate(
      session: session,
      position: position,
      now: DateTime.now(),
      alreadyCheckedIn: alreadyCheckedIn,
    );
    if (!decision.allowed) return decision;

    await _repository.save(
      CheckInRecord(
        eventId: session.id,
        userId: userId,
        position: position,
        distanceMeters: decision.distanceMeters,
        checkedInAt: DateTime.now(),
      ),
    );
    return decision;
  }
}

/// Exposed for the UI so the screen can show distance before the user taps.
class PeekDistance {
  const PeekDistance(this._repository);

  final CheckInRepository _repository;

  Future<GeoCoordinate> call() => _repository.currentPosition();
}
