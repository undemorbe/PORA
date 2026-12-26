import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/auth_and_validation/domain/password_rules.dart';

void main() {
  test('login is trimmed and lowercased', () {
    expect(PasswordRules.normalizeLogin('  Anna.K '), 'anna.k');
  });

  test('login accepts 3 to 32 latin letters, digits and . _ -', () {
    for (final ok in ['abc', 'Anna.K', 'a_b-1', 'a' * 32]) {
      expect(PasswordRules.checkLogin(ok), isNull, reason: ok);
    }
    for (final bad in ['', 'ab', 'анна', 'a b c', 'a@b.c', 'a' * 33]) {
      expect(PasswordRules.checkLogin(bad), LoginIssue.format, reason: bad);
    }
  });

  test('password length is limited like on the server', () {
    PasswordIssue? check(String p) =>
        PasswordRules.checkPassword(p, login: 'anna');
    expect(check('x' * 7), PasswordIssue.tooShort);
    expect(check('x' * 8), isNull);
    expect(check('x' * 72), isNull);
    expect(check('x' * 73), PasswordIssue.tooLong);
    expect(check('ы' * 37), PasswordIssue.tooLong, reason: '74 bytes');
  });

  test('password must differ from the login in any case', () {
    expect(
      PasswordRules.checkPassword('ANNA.KOV', login: ' anna.kov'),
      PasswordIssue.sameAsLogin,
    );
  });
}
