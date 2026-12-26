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
  Future<Either<Failure, ProductChoice>> choose(String name) async {
    try {
      final res = await apiClient.getProductIcon(body: {'name': name});
      return Right(ProductChoice(icon: res.icon, section: res.section ?? ''));
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Map<String, StoredChoice>> load() async {
    final cached = await HiveJsonCache.read(_cacheKey);
    if (cached is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in cached.entries)
        if (key is String) key: ?_decode(value),
    };
  }

  @override
  Future<void> save(Map<String, StoredChoice> icons) =>
      HiveJsonCache.put(_cacheKey, {
        for (final MapEntry(:key, :value) in icons.entries)
          key: {
            'icon': value.choice.icon,
            'section': value.choice.section,
            'asked-at': value.askedAt.millisecondsSinceEpoch,
          },
      });

  static StoredChoice? _decode(Object? value) => switch (value) {
    // До разделов хранилось только имя картинки: такой ответ пора обновить.
    final String icon => (
      choice: ProductChoice(icon: icon),
      askedAt: DateTime.fromMillisecondsSinceEpoch(0),
    ),
    {
      'icon': final String icon,
      'section': final String section,
      'asked-at': final int askedAt,
    } =>
      (
        choice: ProductChoice(icon: icon, section: section),
        askedAt: DateTime.fromMillisecondsSinceEpoch(askedAt),
      ),
    _ => null,
  };
}
