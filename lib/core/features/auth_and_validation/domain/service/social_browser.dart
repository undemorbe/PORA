import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';

/// Открывает страницу или бота, где пользователь подтверждает вход.
abstract class SocialBrowser {
  /// `false` — открыть не удалось.
  Future<bool> open(PendingSocialAuth pending);

  /// Закрывает встроенный браузер, если он ещё открыт.
  Future<void> close();
}
