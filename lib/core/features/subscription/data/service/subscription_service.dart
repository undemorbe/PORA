import 'package:pora/core/features/subscription/data/models/subscription_model.dart';
import 'package:pora/core/features/subscription/domain/entity/plan_details.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
import 'package:pora/core/features/subscription/domain/repository/subscription_repository.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

class SubscriptionService implements SubscriptionRepository {
  const SubscriptionService({required this.apiClient});

  final ApiClient apiClient;

  static const _cacheKey = 'subscription-v1';

  @override
  Future<Either<Failure, SubscriptionEntity>> getStatus() async {
    try {
      return Right(await _save(await apiClient.getSubscription()));
    } catch (e, s) {
      final failure = FailureMapper.map(e, s);
      if (failure.isConnectivity) {
        final cached = await HiveJsonCache.read(_cacheKey);
        if (cached is Map<String, dynamic>) {
          return Right(SubscriptionModel.fromJson(cached));
        }
      }
      return Left(failure);
    }
  }

  @override
  Future<Either<Failure, SubscriptionEntity>> verifyPurchase(
    String token,
  ) async {
    try {
      return Right(
        await _save(
          await apiClient.verifyGooglePurchase(body: {'purchase-token': token}),
        ),
      );
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Either<Failure, List<PlanDetails>>> getPlans() async {
    try {
      return Right((await apiClient.getSubscriptionPlans()).plans);
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<void> clearCache() => HiveJsonCache.invalidate(_cacheKey);

  Future<SubscriptionModel> _save(SubscriptionModel model) async {
    await HiveJsonCache.put(_cacheKey, model.toJson());
    return model;
  }
}
