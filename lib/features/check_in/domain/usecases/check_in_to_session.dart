import '../../../learning/domain/entities/cohort_session.dart';
import '../entities/check_in.dart';
import '../entities/location_fix.dart';
import '../repositories/check_in_repository.dart';
import '../services/check_in_policy.dart';

/// The decision plus the position it was made from, so the screen can show
/// where the learner was standing and whether that reading was approximate.
class CheckInResult {
  const CheckInResult({required this.decision, required this.fix});

  final CheckInDecision decision;
  final LocationFix fix;
}

class CheckInToSession {
  const CheckInToSession(this._repository, this._policy);

  final CheckInRepository _repository;
  final CheckInPolicy _policy;

  Future<CheckInResult> call({
    required String userId,
    required CohortSession session,
    required bool alreadyCheckedIn,
  }) async {
    final fix = await _repository.currentPosition();
    final decision = _policy.evaluate(
      session: session,
      position: fix.coordinate,
      now: DateTime.now(),
      alreadyCheckedIn: alreadyCheckedIn,
    );
    if (!decision.allowed) {
      return CheckInResult(decision: decision, fix: fix);
    }

    await _repository.save(
      CheckInRecord(
        eventId: session.id,
        userId: userId,
        position: fix.coordinate,
        distanceMeters: decision.distanceMeters,
        checkedInAt: DateTime.now(),
      ),
    );
    return CheckInResult(decision: decision, fix: fix);
  }
}

/// Exposed for the UI so the screen can place the learner before they tap.
class PeekDistance {
  const PeekDistance(this._repository);

  final CheckInRepository _repository;

  Future<LocationFix> call() => _repository.currentPosition();
}
