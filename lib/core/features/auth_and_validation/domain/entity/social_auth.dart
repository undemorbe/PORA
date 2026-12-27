/// Сторонний аккаунт для входа; `name` совпадает с именем на сервере.
enum SocialProvider {
  telegram('Telegram'),
  google('Google'),
  apple('Apple');

  const SocialProvider(this.title);

  final String title;

  static SocialProvider? fromWire(String wire) => values.asNameMap()[wire];
}

enum SocialPurpose {
  signIn('sign-in'),
  recover('recover'),
  link('link');

  const SocialPurpose(this.wire);

  final String wire;

  static SocialPurpose? fromWire(String wire) =>
      values.where((value) => value.wire == wire).firstOrNull;
}

/// Ответ сервера на начало входа.
class SocialStart {
  const SocialStart({
    required this.secret,
    required this.url,
    required this.expiresIn,
  });

  final String secret;
  final String url;
  final int expiresIn;
}

/// Начатый вход: [url] подтверждает пользователь, [secret] знает только это
/// устройство — без него код из бота или браузера бесполезен.
class PendingSocialAuth {
  const PendingSocialAuth({
    required this.provider,
    required this.purpose,
    required this.secret,
    required this.url,
    required this.expiresAt,
  });

  final SocialProvider provider;
  final SocialPurpose purpose;
  final String secret;
  final String url;
  final DateTime expiresAt;
}
