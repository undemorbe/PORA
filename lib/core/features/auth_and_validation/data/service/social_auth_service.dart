import 'package:pora/core/features/auth_and_validation/data/datasource/remote/social_auth_remote.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/social_auth_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/extensions/either.dart';

class SocialAuthService implements SocialAuthRepository {
  const SocialAuthService({required this.remote});

  final SocialAuthRemote remote;

  /// Куда вернуться после подтверждения: `pora://auth`.
  static const _client = 'app';

  @override
  Future<Either<Failure, List<SocialProvider>>> providers() =>
      _guard(remote.providers);

  @override
  Future<Either<Failure, SocialStart>> start({
    required SocialProvider provider,
    required SocialPurpose purpose,
  }) => _guard(
    () => remote.start({
      'provider': provider.name,
      'purpose': purpose.wire,
      'client': _client,
    }),
  );

  @override
  Future<Either<Failure, TokensEntity>> complete({
    required String secret,
    required String code,
    required String? deviceToken,
    required String deviceType,
  }) => _guard(
    () => remote.complete({
      'secret': secret,
      'code': code,
      'device-token': ?deviceToken,
      'device-type': deviceType,
    }),
  );

  @override
  Future<Either<Failure, TokensEntity>> recover({
    required String secret,
    required String code,
    required String password,
    required String? deviceToken,
    required String deviceType,
  }) => _guard(
    () => remote.recover({
      'secret': secret,
      'code': code,
      'password': password,
      'device-token': ?deviceToken,
      'device-type': deviceType,
    }),
  );

  @override
  Future<Either<Failure, List<SocialProvider>>> links() => _guard(remote.links);

  @override
  Future<Either<Failure, SocialStart>> startLink({
    required SocialProvider provider,
    String? currentPassword,
  }) => _guard(
    () => remote.startLink({
      'provider': provider.name,
      'client': _client,
      'current-password': ?currentPassword,
    }),
  );

  @override
  Future<Either<Failure, void>> completeLink({
    required String secret,
    required String code,
  }) => _guard(() => remote.completeLink({'secret': secret, 'code': code}));

  static Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }
}
