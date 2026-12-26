import 'dart:convert';

enum LoginIssue { format }

enum PasswordIssue { tooShort, tooLong, sameAsLogin }

/// Правила логина и пароля — те же, что проверяет сервер.
abstract final class PasswordRules {
  static const minLength = 8;

  /// Предел bcrypt; считается в байтах, не в символах.
  static const maxBytes = 72;

  static final _login = RegExp(r'^[a-z0-9._-]{3,32}$');

  static String normalizeLogin(String raw) => raw.trim().toLowerCase();

  static LoginIssue? checkLogin(String raw) =>
      _login.hasMatch(normalizeLogin(raw)) ? null : LoginIssue.format;

  static PasswordIssue? checkPassword(
    String password, {
    required String login,
  }) {
    if (password.runes.length < minLength) return PasswordIssue.tooShort;
    if (utf8.encode(password).length > maxBytes) return PasswordIssue.tooLong;
    if (password.toLowerCase() == normalizeLogin(login)) {
      return PasswordIssue.sameAsLogin;
    }
    return null;
  }
}
