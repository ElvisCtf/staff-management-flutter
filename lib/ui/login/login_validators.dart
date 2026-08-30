/// Pure, UI-independent input validators for the login form.
class LoginValidators {
  const LoginValidators._();

  // Pragmatic RFC-5322-lite pattern (local part @ domain with a TLD).
  static final RegExp _email = RegExp(
    r'^[\w.!#$%&’*+/=?^`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$',
  );

  // Constraint: letters and/or numbers only, length 6–10.
  static final RegExp _password = RegExp(r'^[A-Za-z0-9]{6,10}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    if (!_email.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (!_password.hasMatch(v)) {
      return 'Use only letters and numbers, 6–10 characters';
    }
    return null;
  }

  static bool isValidEmail(String value) => email(value) == null;

  static bool isValidPassword(String value) => password(value) == null;
}
