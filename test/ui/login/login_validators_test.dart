import 'package:flutter_test/flutter_test.dart';
import 'package:staff_management_flutter/ui/login/login_validators.dart';

void main() {
  group('email validator', () {
    test('rejects empty', () {
      expect(LoginValidators.email(''), isNotNull);
      expect(LoginValidators.email(null), isNotNull);
    });

    test('rejects malformed', () {
      for (final bad in ['foo', 'foo@', '@bar.com', 'a@b', 'a b@c.com']) {
        expect(LoginValidators.email(bad), isNotNull, reason: bad);
      }
    });

    test('accepts valid addresses (ignoring surrounding spaces)', () {
      for (final ok in [
        'eve.holt@reqres.in',
        '  user@example.com  ',
        'name+tag@sub.domain.org',
      ]) {
        expect(LoginValidators.email(ok), isNull, reason: ok);
      }
    });
  });

  group('password validator', () {
    test('rejects empty and too short/long', () {
      expect(LoginValidators.password(''), isNotNull);
      expect(LoginValidators.password('abc12'), isNotNull); // 5
      expect(LoginValidators.password('abcdefg1234'), isNotNull); // 11
    });

    test('rejects disallowed characters', () {
      expect(LoginValidators.password('abc-123'), isNotNull);
      expect(LoginValidators.password('abc 123'), isNotNull);
      expect(LoginValidators.password('secret!1'), isNotNull);
    });

    test('accepts letters+digits within 6-10 (no digit required)', () {
      expect(LoginValidators.password('cityslicka'), isNull); // letters only
      expect(LoginValidators.password('abc123'), isNull); // 6 mixed
      expect(LoginValidators.password('1234567890'), isNull); // 10 digits
    });
  });
}
