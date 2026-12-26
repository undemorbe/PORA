import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/tokens_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

class FakeTokens implements TokensRepository {
  TokensEntity current = const TokensModel(accessToken: 'a', refreshToken: 'r');
  Failure? refreshFailure;
  Failure? saveFailure;
  final refreshed = <String>[];
  TokensEntity? saved;

  @override
  Future<Either<Failure, TokensEntity>> getTokens() async => Right(current);

  @override
  Future<Either<Failure, TokensEntity>> refreshTokens({
    required String refreshToken,
  }) async {
    refreshed.add(refreshToken);
    final f = refreshFailure;
    if (f != null) return Left(f);
    return Right(const TokensModel(accessToken: 'a2', refreshToken: 'r2'));
  }

  @override
  Future<Either<Failure, void>> saveTokens({
    required TokensEntity tokens,
  }) async {
    final f = saveFailure;
    if (f != null) return Left(f);
    saved = tokens;
    return Right(null);
  }
}
