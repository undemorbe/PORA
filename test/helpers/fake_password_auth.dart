import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/password_auth_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Запоминает последний запрос; [failure] — ответ с ошибкой.
class FakePasswordAuth implements PasswordAuthRepository {
  Failure? failure;
  String login = '';
  String status = '';
  String? lastCall;
  String? lastLogin;
  String? lastCurrentPassword;

  Future<Either<Failure, T>> _answer<T>(T value) async {
    final f = failure;
    return f == null ? Right(value) : Left(f);
  }

  @override
  Future<Either<Failure, TokensEntity>> signIn({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) {
    lastCall = 'signIn';
    lastLogin = login;
    return _answer(_tokens);
  }

  @override
  Future<Either<Failure, TokensEntity>> register({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) {
    lastCall = 'register';
    lastLogin = login;
    return _answer(_tokens);
  }

  @override
  Future<Either<Failure, String>> currentLogin() => _answer(login);

  @override
  Future<Either<Failure, void>> setPassword({
    required String login,
    required String password,
    String? currentPassword,
  }) {
    lastCall = 'setPassword';
    lastLogin = login;
    lastCurrentPassword = currentPassword;
    return _answer(null);
  }

  TokensEntity get _tokens => TokensModel(
    accessToken: 'new-access',
    refreshToken: 'new-refresh',
    status: status,
  );
}
