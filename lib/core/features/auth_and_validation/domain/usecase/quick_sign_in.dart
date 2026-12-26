import 'package:pora/core/features/auth_and_validation/domain/repository/quick_sign_in_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/tokens_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/internal/errors/failure.dart';

enum QuickSignInResult {
  success,
  cancelled,
  lockedOut,
  unavailable,

  /// Сервер больше не принимает сохранённую сессию — нужен обычный вход.
  expired,

  /// Нет сети или временная ошибка — можно попробовать ещё раз.
  failed,
}

/// Вход по отпечатку, лицу или коду экрана вместо пароля и кода.
///
/// После обычного выхода сессия остаётся в защищённом хранилище, и проверка
/// владельца возвращает в неё. Проверку делает приложение: сам токен
/// биометрией не зашифрован.
class QuickSignIn {
  const QuickSignIn({
    required this.sessions,
    required this.device,
    required this.tokens,
  });

  final QuickSignInRepository sessions;
  final DeviceAuth device;
  final TokensRepository tokens;

  Future<DeviceAuthMethod?> method() => device.method();

  Future<bool> isEnabled() => sessions.isEnabled();

  /// Включает только после успешной проверки владельца.
  Future<DeviceAuthResult> enable({
    required String title,
    required String reason,
  }) async {
    final result = await device.confirm(title: title, reason: reason);
    if (result == DeviceAuthResult.success) await sessions.enable();
    return result;
  }

  Future<void> forget() => sessions.clear();

  /// Перед выходом: оставляет сессию для быстрого входа. `false` — быстрый
  /// вход выключен или сессии нет, выходить надо полностью.
  Future<bool> keepSession() async {
    if (!await sessions.isEnabled()) return false;
    final current = await tokens.getTokens();
    if (current.isLeft || current.right.refreshToken.isEmpty) return false;
    try {
      await sessions.saveSession(current.right.refreshToken);
      return true;
    } on Exception {
      return false; // хранилище недоступно — безопаснее выйти полностью
    }
  }

  /// Чем можно войти прямо сейчас; `null` — предлагать нечего.
  Future<DeviceAuthMethod?> offer() async =>
      await sessions.savedSession() == null ? null : await device.method();

  Future<QuickSignInResult> signIn({
    required String title,
    required String reason,
  }) async {
    final session = await sessions.savedSession();
    if (session == null) return QuickSignInResult.expired;

    switch (await device.confirm(title: title, reason: reason)) {
      case DeviceAuthResult.success:
        break;
      case DeviceAuthResult.cancelled:
        return QuickSignInResult.cancelled;
      case DeviceAuthResult.lockedOut:
        return QuickSignInResult.lockedOut;
      case DeviceAuthResult.unavailable:
        return QuickSignInResult.unavailable;
    }

    final refreshed = await tokens.refreshTokens(refreshToken: session);
    if (refreshed.isLeft) {
      if (!_isRejected(refreshed.left)) return QuickSignInResult.failed;
      await sessions.removeSession();
      return QuickSignInResult.expired;
    }
    final saved = await tokens.saveTokens(tokens: refreshed.right);
    if (saved.isLeft) return QuickSignInResult.failed;
    await sessions.removeSession();
    return QuickSignInResult.success;
  }

  /// Сервер ответил отказом; сеть, 5xx и 429 — временные, сессию не трогаем.
  static bool _isRejected(Failure failure) =>
      failure is ApiFailure &&
      failure.statusCode != null &&
      !failure.isConnectivity;
}
