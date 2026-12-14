import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/core/utils/geo.dart';
import 'package:talentlink/features/check_in/domain/entities/check_in.dart';
import 'package:talentlink/features/check_in/domain/services/check_in_policy.dart';
import 'package:talentlink/features/learning/domain/entities/cohort_session.dart';

void main() {
  const venue = GeoCoordinate(29.9603, 31.2569);
  final startsAt = DateTime(2026, 12, 15, 10);
  final session = CohortSession(
    id: 'cohort-cairo-01',
    title: 'Clean Architecture in Flutter',
    trainer: 'Nour El Din',
    venueName: 'GlobalTech Cairo Hub',
    location: venue,
    startsAt: startsAt,
    endsAt: startsAt.add(const Duration(hours: 2)),
    radiusMeters: 150,
  );
  const policy = CheckInPolicy();

  test('allows a position inside the radius during the window', () {
    final decision = policy.evaluate(
      session: session,
      position: const GeoCoordinate(29.9605, 31.2571),
      now: startsAt,
      alreadyCheckedIn: false,
    );
    expect(decision.allowed, isTrue);
    expect(decision.distanceMeters, lessThan(150));
  });

  test('rejects a position outside the radius and reports distance', () {
    final decision = policy.evaluate(
      session: session,
      position: const GeoCoordinate(30.0444, 31.2357),
      now: startsAt,
      alreadyCheckedIn: false,
    );
    expect(decision.allowed, isFalse);
    expect(decision.rejection, CheckInRejection.tooFar);
    expect(decision.message, contains('Move within 150 m'));
  });

  test('rejects a check-in before the window opens', () {
    final decision = policy.evaluate(
      session: session,
      position: venue,
      now: startsAt.subtract(const Duration(hours: 1)),
      alreadyCheckedIn: false,
    );
    expect(decision.rejection, CheckInRejection.tooEarly);
  });

  test('rejects a check-in after the window closes', () {
    final decision = policy.evaluate(
      session: session,
      position: venue,
      now: startsAt.add(const Duration(hours: 1)),
      alreadyCheckedIn: false,
    );
    expect(decision.rejection, CheckInRejection.tooLate);
  });

  test('rejects a duplicate check-in', () {
    final decision = policy.evaluate(
      session: session,
      position: venue,
      now: startsAt,
      alreadyCheckedIn: true,
    );
    expect(decision.rejection, CheckInRejection.alreadyCheckedIn);
  });

  test('distance helper is accurate for a known pair', () {
    const cairo = GeoCoordinate(30.0444, 31.2357);
    const giza = GeoCoordinate(30.0131, 31.2089);
    final metres = cairo.distanceTo(giza);
    expect(metres, greaterThan(3000));
    expect(metres, lessThan(5000));
  });
}
