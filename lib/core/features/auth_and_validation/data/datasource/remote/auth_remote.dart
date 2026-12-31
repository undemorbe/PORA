import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/extensions/string_extension.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

abstract class AuthRemote {
  Future<Either<Failure, Success>> sendOtp({required String destination});
  Future<Either<Failure, TokensEntity>> verifyOtp({
    required String destination,
    required String otp,
    required String? deviceToken,
    required String deviceType,
  });
}

class AuthRemoteImpl implements AuthRemote {
  final ApiClient apiClient;

  AuthRemoteImpl({required this.apiClient});

  @override
  Future<Either<Failure, Success>> sendOtp({
    required String destination,
  }) async {
    try {
      if (destination.isValidEmail()) {
        final val = await apiClient
            .sendOtp(destination: {'email': destination})
            .then((_) {
              return const ServerSuccess();
            });
        return Right(val);
      }
      return Left(const ValidationFailure('Invalid destination'));
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Either<Failure, TokensEntity>> verifyOtp({
    required String destination,
    required String otp,
    required String? deviceToken,
    required String deviceType,
  }) async {
    Map<String, dynamic> baseBody() => {
      'otp': otp,
      'device-token': deviceToken,
      'device-type': deviceType,
    };
    try {
      if (destination.isValidEmail()) {
        final value = await apiClient.verifyOtp(
          body: {...baseBody(), 'email': destination},
        );
        return Right(value);
      } else {
        return Left(const ValidationFailure('Invalid destination'));
      }
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }
}
