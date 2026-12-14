import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talentlink/core/di/injection.dart';
import 'package:talentlink/features/check_in/presentation/pages/check_in_page.dart';
import 'package:talentlink/features/learning/data/datasources/mock_rest_catalogue_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the check-in page opens and accepts the demo check-in', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies(useFirebase: false);

    final session = MockRestCatalogueDataSource.demoSession(DateTime.now());
    await tester.pumpWidget(
      MaterialApp(
        home: CheckInPage(
          session: session,
          userId: 'demo-learner',
          alreadyCheckedIn: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Venue check-in'), findsOneWidget);
    expect(find.text('Demo check-in: try it now'), findsOneWidget);
    expect(find.textContaining('Checked in'), findsWidgets);
    expect(find.text('Checked in'), findsOneWidget);
  });
}
