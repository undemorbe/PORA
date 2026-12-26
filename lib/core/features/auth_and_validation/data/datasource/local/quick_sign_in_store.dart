import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/quick_sign_in_repository.dart';
import 'package:pora/core/internal/logging/logger.dart';

class QuickSignInStore implements QuickSignInRepository {
  const QuickSignInStore();

  static const _enabledKey = 'quick_sign_in_enabled';
  static const _sessionKey = 'quick_sign_in_session';

  static const _storage = FlutterSecureStorage();

  /// Нечитаемое хранилище равно выключенному быстрому входу: экран входа
  /// и выход должны работать и без него.
  static Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException catch (e) {
      Logger.talker.warning('quick sign-in storage: ${e.code}');
      return null;
    }
  }

  @override
  Future<bool> isEnabled() async => await _read(_enabledKey) == 'true';

  @override
  Future<void> enable() => _storage.write(key: _enabledKey, value: 'true');

  @override
  Future<String?> savedSession() => _read(_sessionKey);

  @override
  Future<void> saveSession(String refreshToken) =>
      _storage.write(key: _sessionKey, value: refreshToken);

  @override
  Future<void> removeSession() => _storage.delete(key: _sessionKey);

  @override
  Future<void> clear() async {
    await _storage.delete(key: _enabledKey);
    await _storage.delete(key: _sessionKey);
  }
}
