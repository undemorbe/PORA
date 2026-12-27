import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/social_auth_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_browser.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_returns.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Вход через Telegram, Google и Apple: сервер выдаёт ссылку и секрет,
/// пользователь подтверждает по ссылке, код возвращается в приложение.
class SocialAuth {
  const SocialAuth({
    required this.repository,
    required this.pending,
    required this.returns,
    required this.browser,
  });

  final SocialAuthRepository repository;
  final PendingSocialAuthRepository pending;
  final SocialReturns returns;
  final SocialBrowser browser;

  /// Старый сервер или нет сети — пусто: показывать нечего.
  Future<List<SocialProvider>> providers() async {
    final result = await repository.providers();
    return result.isRight ? result.right : const [];
  }

  Future<Either<Failure, List<SocialProvider>>> links() => repository.links();

  Future<Either<Failure, PendingSocialAuth>> begin({
    required SocialProvider provider,
    required SocialPurpose purpose,
    String? currentPassword,
  }) async {
    final result = purpose == SocialPurpose.link
        ? await repository.startLink(
            provider: provider,
            currentPassword: currentPassword,
          )
        : await repository.start(provider: provider, purpose: purpose);
    if (result.isLeft) return Left(result.left);

    final started = result.right;
    final auth = PendingSocialAuth(
      provider: provider,
      purpose: purpose,
      secret: started.secret,
      url: started.url,
      expiresAt: DateTime.now().add(Duration(seconds: started.expiresIn)),
    );
    returns.take();
    await pending.save(auth);
    if (!await browser.open(auth)) {
      await pending.clear();
      return Left(const UnexpectedFailure('Could not open the sign-in page'));
    }
    return Right(auth);
  }

  /// Вход, прерванный выгрузкой приложения, если по нему уже вернулись.
  Future<PendingSocialAuth?> interrupted() async {
    if (returns.isEmpty) return null;
    final auth = await pending.read();
    final usable = auth != null && auth.expiresAt.isAfter(DateTime.now());
    // Привязка продолжается только на своём экране.
    if (usable && auth.purpose != SocialPurpose.link) return auth;
    returns.take();
    return null;
  }

  /// Сессия; `null` — привязка. [password] нужен только восстановлению.
  Future<Either<Failure, TokensEntity?>> finish(
    PendingSocialAuth auth, {
    required String code,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) async {
    final Either<Failure, TokensEntity?> result = switch (auth.purpose) {
      SocialPurpose.signIn => await repository.complete(
        secret: auth.secret,
        code: code,
        deviceToken: deviceToken,
        deviceType: deviceType,
      ),
      SocialPurpose.recover => await repository.recover(
        secret: auth.secret,
        code: code,
        password: password,
        deviceToken: deviceToken,
        deviceType: deviceType,
      ),
      SocialPurpose.link => await _finishLink(auth, code),
    };
    if (result.isRight) await pending.clear();
    return result;
  }

  Future<Either<Failure, TokensEntity?>> _finishLink(
    PendingSocialAuth auth,
    String code,
  ) async {
    final result = await repository.completeLink(
      secret: auth.secret,
      code: code,
    );
    return result.isLeft ? Left(result.left) : Right(null);
  }
}
