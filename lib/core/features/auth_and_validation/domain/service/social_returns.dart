import 'package:flutter/foundation.dart';

/// Возврат из браузера или бота; [code] `null` — вход отменён.
class SocialReturn {
  const SocialReturn(this.code);

  final String? code;
}

/// Ссылки `pora://auth?code=…`. Хранит последнюю, пока её не заберёт экран:
/// при холодном запуске ссылка приходит раньше экрана.
class SocialReturns extends ChangeNotifier {
  static final _code = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  SocialReturn? _last;

  bool get isEmpty => _last == null;

  /// `true` — ссылка относится ко входу. Схему может открыть любое приложение,
  /// поэтому код проверяется, а без секрета этого устройства он не сработает.
  bool accept(Uri uri) {
    if (uri.scheme != 'pora' || uri.host != 'auth') return false;
    final code = uri.queryParameters['code'];
    _last = SocialReturn(code != null && _code.hasMatch(code) ? code : null);
    notifyListeners();
    return true;
  }

  SocialReturn? take() {
    final last = _last;
    _last = null;
    return last;
  }
}
