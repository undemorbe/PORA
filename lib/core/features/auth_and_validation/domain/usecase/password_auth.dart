import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/password_rules.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/password_auth_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

class SignInWithPasswordUseCase {
  const SignInWithPasswordUseCase({required this.repository});
  final PasswordAuthRepository repository;

  Future<Either<Failure, TokensEntity>> call({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) => repository.signIn(
    login: PasswordRules.normalizeLogin(login),
    password: password,
    deviceToken: deviceToken,
    deviceType: deviceType,
  );
}

class RegisterWithPasswordUseCase {
  const RegisterWithPasswordUseCase({required this.repository});
  final PasswordAuthRepository repository;

  Future<Either<Failure, TokensEntity>> call({
    required String login,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) => repository.register(
    login: PasswordRules.normalizeLogin(login),
    password: password,
    deviceToken: deviceToken,
    deviceType: deviceType,
  );
}

class GetPasswordLoginUseCase {
  const GetPasswordLoginUseCase({required this.repository});
  final PasswordAuthRepository repository;

  Future<Either<Failure, String>> call() => repository.currentLogin();
}

class SetPasswordUseCase {
  const SetPasswordUseCase({required this.repository});
  final PasswordAuthRepository repository;

  Future<Either<Failure, void>> call({
    required String login,
    required String password,
    String? currentPassword,
  }) => repository.setPassword(
    login: PasswordRules.normalizeLogin(login),
    password: password,
    currentPassword: currentPassword,
  );
}
