import 'package:pora/core/features/auth_and_validation/data/datasource/remote/password_auth_remote.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/password_auth_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/extensions/either.dart';

class PasswordAuthService implements PasswordAuthRepository {
  const PasswordAuthService({required this.remote});

  final PasswordAuthRemote remote;

  @override
  Future<Either<Failure, TokensEntity>> signIn({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) => _guard(
    () => remote.signIn(_authBody(login, password, deviceToken, deviceType)),
  );

  @override
  Future<Either<Failure, TokensEntity>> register({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) => _guard(
    () => remote.register(_authBody(login, password, deviceToken, deviceType)),
  );

  @override
  Future<Either<Failure, String>> currentLogin() => _guard(remote.currentLogin);

  @override
  Future<Either<Failure, void>> setPassword({
    required String login,
    required String password,
    String? currentPassword,
  }) => _guard(
    () => remote.setPassword({
      'login': login,
      'password': password,
      'current-password': ?currentPassword,
    }),
  );

  static Map<String, dynamic> _authBody(
    String login,
    String password,
    String? deviceToken,
    String deviceType,
  ) => {
    'login': login,
    'password': password,
    'device-token': ?deviceToken,
    'device-type': deviceType,
  };

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }
}
