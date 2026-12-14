import 'package:flutter_test/flutter_test.dart';
import 'package:talentlink/core/utils/validators.dart';

void main() {
  group('email validation', () {
    test('accepts a work address', () {
      expect(Validators.email('aya@globaltech.example'), isNull);
    });

    test('rejects an empty value', () {
      expect(Validators.email('  '), 'Enter your work email.');
    });

    test('rejects a malformed address', () {
      expect(Validators.email('aya@globaltech'), isNotNull);
      expect(Validators.email('aya.globaltech.example'), isNotNull);
    });
  });

  group('password validation', () {
    test('accepts letters and digits with eight characters', () {
      expect(Validators.password('Talent123'), isNull);
    });

    test('rejects short passwords', () {
      expect(Validators.password('Tal1'), 'Use at least 8 characters.');
    });

    test('rejects digits only', () {
      expect(Validators.password('12345678'),
          'Use at least one letter and one number.');
    });
  });
}
