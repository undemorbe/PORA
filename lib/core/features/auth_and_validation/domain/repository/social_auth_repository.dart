import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Вход, восстановление и привязка через Telegram, Google и Apple.
abstract class SocialAuthRepository {
  /// Способы, настроенные на сервере.
  Future<Either<Failure, List<SocialProvider>>> providers();

  Future<Either<Failure, SocialStart>> start({
    required SocialProvider provider,
    required SocialPurpose purpose,
  });

  Future<Either<Failure, TokensEntity>> complete({
    required String secret,
    required String code,
    required String? deviceToken,
    required String deviceType,
  });

  /// Задаёт новый пароль аккаунту, к которому привязан Telegram.
  Future<Either<Failure, TokensEntity>> recover({
    required String secret,
    required String code,
    required String password,
    required String? deviceToken,
    required String deviceType,
  });

  /// Что привязано к текущему пользователю.
  Future<Either<Failure, List<SocialProvider>>> links();

  /// [currentPassword] обязателен, если пароль уже задан.
  Future<Either<Failure, SocialStart>> startLink({
    required SocialProvider provider,
    String? currentPassword,
  });

  Future<Either<Failure, void>> completeLink({
    required String secret,
    required String code,
  });
}

/// Начатый вход переживает выгрузку приложения, пока открыт браузер или бот.
abstract class PendingSocialAuthRepository {
  Future<PendingSocialAuth?> read();
  Future<void> save(PendingSocialAuth pending);
  Future<void> clear();
}
