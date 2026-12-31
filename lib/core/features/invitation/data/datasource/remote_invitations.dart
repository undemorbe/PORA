import 'package:pora/core/features/invitation/domain/entity/link_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

abstract class RemoteInvitations {
  Future<Either<Failure, LinkCodeEntity>> getInviteCode({
    required String familyId,
  });
  Future<Either<Failure, Success>> connectWithInviteCode({
    required String code,
  });
}

class RemoteInvitationsImpl implements RemoteInvitations {
  final ApiClient apiClient;

  const RemoteInvitationsImpl({required this.apiClient});

  @override
  Future<Either<Failure, LinkCodeEntity>> getInviteCode({
    required String familyId,
  }) async {
    try {
      final result = await apiClient.getLinkCodeOfConcreteFamily(
        familyId: familyId,
      );
      return Right(result);
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Either<Failure, Success>> connectWithInviteCode({
    required String code,
  }) async {
    try {
      await apiClient.joinFamily(code: code);
      return Right(const ServerSuccess());
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }
}
