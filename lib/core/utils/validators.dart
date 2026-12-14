/// Pure validation rules shared by the onboarding forms and the tests.
class Validators {
  const Validators._();

  static final RegExp _email = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$',
  );

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter your work email.';
    if (!_email.hasMatch(text)) return 'Enter a valid email address.';
    return null;
  }

  static String? fullName(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter your full name.';
    if (text.length < 2) return 'Enter your full name.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter your password.';
    if (text.length < 8) return 'Use at least 8 characters.';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
    final hasDigit = RegExp(r'[0-9]').hasMatch(text);
    if (!hasLetter || !hasDigit) {
      return 'Use at least one letter and one number.';
    }
    return null;
  }

  static bool isValid(String? emailValue, String? passwordValue) =>
      email(emailValue) == null && password(passwordValue) == null;
}
