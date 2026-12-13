import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/domain/learning.dart';

void main() {
  final t = DateTime.utc(2026, 12, 13, 18);
  final row = Cohort(
    't',
    'Title',
    'Venue',
    30,
    31,
    t,
    t.add(const Duration(hours: 1)),
  );
  const policy = CheckInPolicy(radiusMeters: 150);
  test(
    'accepts on-site location inside time window',
    () => expect(policy.rejection(row, t, 30, 31), isNull),
  );
  test(
    'rejects an off-site location',
    () => expect(policy.rejection(row, t, 30.01, 31), isNotNull),
  );
  test('rejects when session closes or coordinates are invalid', () {
    expect(
      policy.rejection(row, t.add(const Duration(hours: 1)), 30, 31),
      isNotNull,
    );
    expect(policy.rejection(row, t, 99, 31), isNotNull);
  });
}
