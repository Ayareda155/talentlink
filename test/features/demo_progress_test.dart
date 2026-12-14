import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talentlink/features/auth/data/datasources/demo_store.dart';
import 'package:talentlink/features/learning/data/datasources/demo_progress_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a new account starts with no completed modules', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = DemoProgressDataSource(store: await DemoStore.open());

    final first = await progress.watch('demo-user-one').first;
    expect(first, isEmpty);
  });

  test('progress belongs to the account that made it', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = DemoProgressDataSource(store: await DemoStore.open());

    await progress.markComplete('demo-user-one', 'mod-01', DateTime(2026, 12, 14));

    final firstUser = await progress.watch('demo-user-one').first;
    final secondUser = await progress.watch('demo-user-two').first;

    expect(firstUser.map((item) => item.moduleId), contains('mod-01'));
    expect(secondUser, isEmpty);
  });

  test('progress survives a reload of the app', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await DemoStore.open();
    final progress = DemoProgressDataSource(store: store);
    await progress.markComplete('demo-user-one', 'mod-02', DateTime(2026, 12, 14));

    final reopened = DemoProgressDataSource(store: store);
    final restored = await reopened.watch('demo-user-one').first;

    expect(restored.map((item) => item.moduleId), contains('mod-02'));
  });
}
