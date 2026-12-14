import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talentlink/core/di/injection.dart';
import 'package:talentlink/core/utils/geo.dart';
import 'package:talentlink/features/check_in/domain/entities/check_in.dart';
import 'package:talentlink/features/check_in/domain/entities/location_fix.dart';
import 'package:talentlink/features/check_in/domain/repositories/check_in_repository.dart';
import 'package:talentlink/features/check_in/domain/services/check_in_policy.dart';
import 'package:talentlink/features/check_in/domain/usecases/check_in_to_session.dart';
import 'package:talentlink/features/check_in/presentation/pages/check_in_page.dart';
import 'package:talentlink/features/learning/domain/entities/cohort_session.dart';

const GeoCoordinate _venue = GeoCoordinate(29.9603, 31.2569);

class _FakeCheckInRepository implements CheckInRepository {
  _FakeCheckInRepository(this.coordinate);

  final GeoCoordinate coordinate;
  final List<CheckInRecord> saved = [];

  @override
  Future<LocationFix> currentPosition() async => LocationFix(coordinate: coordinate);

  @override
  Future<void> save(CheckInRecord record) async => saved.add(record);

  @override
  Stream<List<CheckInRecord>> history(String userId) => Stream.value(const []);
}

CohortSession _session({required DateTime startsAt}) => CohortSession(
      id: 'cohort-test-01',
      title: 'Clean Architecture in Flutter',
      trainer: 'Nour El Din',
      venueName: 'GlobalTech Cairo Hub, Maadi',
      location: _venue,
      startsAt: startsAt,
      endsAt: startsAt.add(const Duration(hours: 2)),
      radiusMeters: 150,
    );

void _useFakeRepository(_FakeCheckInRepository fake) {
  if (getIt.isRegistered<CheckInRepository>()) getIt.unregister<CheckInRepository>();
  getIt.registerLazySingleton<CheckInRepository>(() => fake);
  if (getIt.isRegistered<CheckInToSession>()) getIt.unregister<CheckInToSession>();
  getIt.registerLazySingleton<CheckInToSession>(
    () => CheckInToSession(fake, const CheckInPolicy()),
  );
}

Future<void> _pump(WidgetTester tester, CohortSession session) async {
  await tester.pumpWidget(
    MaterialApp(
      home: CheckInPage(
        session: session,
        userId: 'demo-learner',
        alreadyCheckedIn: false,
      ),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies(useFirebase: false);
  });

  testWidgets('inside the window the learner is checked in', (tester) async {
    _useFakeRepository(_FakeCheckInRepository(_venue));
    await _pump(tester, _session(startsAt: DateTime.now()));

    expect(tester.takeException(), isNull);
    expect(find.text('Venue check-in'), findsOneWidget);
    expect(find.textContaining('Checked in'), findsWidgets);
    expect(find.text('Checked in'), findsOneWidget);
  });

  testWidgets('before the window it says the time has not come yet', (tester) async {
    _useFakeRepository(_FakeCheckInRepository(_venue));
    await _pump(tester, _session(startsAt: DateTime.now().add(const Duration(days: 1))));

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Check-in has not opened yet'), findsOneWidget);
    expect(find.textContaining('It opens at'), findsOneWidget);
  });

  testWidgets('outside the radius it reports the real distance', (tester) async {
    _useFakeRepository(_FakeCheckInRepository(const GeoCoordinate(30.0444, 31.2357)));
    await _pump(tester, _session(startsAt: DateTime.now()));

    expect(find.textContaining('from the venue'), findsWidgets);
    expect(find.text('Checked in'), findsNothing);
  });
}
