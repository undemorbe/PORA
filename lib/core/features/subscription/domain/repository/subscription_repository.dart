import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

abstract class SubscriptionRepository {
  /// Текущее состояние; без сети — последнее сохранённое.
  Future<Either<Failure, SubscriptionEntity>> getStatus();

  /// Проверяет покупку на сервере и включает Premium.
  Future<Either<Failure, SubscriptionEntity>> verifyPurchase(String token);

  Future<void> clearCache();
}
