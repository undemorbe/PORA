import 'package:pora/core/features/catalog/domain/product_icon_repository.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

class ProductIconService implements ProductIconRepository {
  const ProductIconService({required this.apiClient});

  final ApiClient apiClient;

  static const _cacheKey = 'product-icons-v1';

  @override
  Future<Either<Failure, String>> choose(String name) async {
    try {
      return Right((await apiClient.getProductIcon(body: {'name': name})).icon);
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Map<String, String>> load() async {
    final cached = await HiveJsonCache.read(_cacheKey);
    if (cached is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in cached.entries)
        if (key is String && value is String) key: value,
    };
  }

  @override
  Future<void> save(Map<String, String> icons) =>
      HiveJsonCache.put(_cacheKey, icons);
}
