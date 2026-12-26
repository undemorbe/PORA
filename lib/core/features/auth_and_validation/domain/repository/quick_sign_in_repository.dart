/// Хранит настройку быстрого входа и сессию, в которую он возвращает.
abstract class QuickSignInRepository {
  Future<bool> isEnabled();
  Future<void> enable();

  /// Refresh-токен, оставленный при выходе; `null` — вернуться некуда.
  Future<String?> savedSession();
  Future<void> saveSession(String refreshToken);
  Future<void> removeSession();

  /// Выключает быстрый вход и забывает сессию.
  Future<void> clear();
}
