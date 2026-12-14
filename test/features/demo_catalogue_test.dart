import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/features/learning/data/datasources/mock_rest_catalogue_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the demo catalogue opens with a check-in session that is open now', () async {
    final catalogue = await const MockRestCatalogueDataSource().load();

    final demo = catalogue.sessions.first;
    expect(demo.id, 'cohort-demo-now');
    expect(demo.isOpen, isTrue);
    expect(demo.startsAt.isAfter(DateTime.now()), isTrue);
    // The rest of the mock REST payload is untouched.
    expect(catalogue.sessions, hasLength(4));
    expect(catalogue.modules, hasLength(5));
  });

  test('the demo session starts a few minutes from now', () {
    final now = DateTime(2026, 12, 14, 20);
    final session = MockRestCatalogueDataSource.demoSession(now);

    expect(session.startsAt, now.add(const Duration(minutes: 5)));
    expect(session.isOpenAt(now), isTrue);
  });
}
