import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Вход, регистрация и настройка входа по логину и паролю.
abstract class PasswordAuthRepository {
  Future<Either<Failure, TokensEntity>> signIn({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  });

  Future<Either<Failure, TokensEntity>> register({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  });

  /// Логин текущего пользователя; пустая строка — пароль ещё не задан.
  Future<Either<Failure, String>> currentLogin();

  /// [currentPassword] обязателен, если пароль уже задан.
  Future<Either<Failure, void>> setPassword({
    required String login,
    required String password,
    String? currentPassword,
  });
}
