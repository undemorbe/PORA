import 'package:mobx/mobx.dart';
import 'package:pora/core/features/item_sets/data/item_sets_remote.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/cache/offline_policy.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

part 'item_sets_store.g.dart';

class ItemSetsStore = _ItemSetsStoreBase with _$ItemSetsStore;

/// Хранилище снимка наборов; по умолчанию [HiveJsonCache].
class ItemSetsCache {
  const ItemSetsCache();

  Future<void> put(String key, Object value) => HiveJsonCache.put(key, value);
  Future<dynamic> read(String key) => HiveJsonCache.read(key);
}

abstract class _ItemSetsStoreBase with Store {
  _ItemSetsStoreBase({
    required this.remote,
    // Передаётся через `ItemSetsStore(...)` — анализатор этого не видит.
    // ignore: unused_element_parameter
    this.cache = const ItemSetsCache(),
  });

  final ItemSetsRemote remote;
  final ItemSetsCache cache;

  static const cacheKey = 'item-sets-v1';

  /// Свои наборы: личные и семей, сначала новые.
  @observable
  List<ItemSetEntity> own = const [];

  @observable
  bool isLoading = false;

  /// Показаны наборы из кэша: сервер недоступен.
  @observable
  bool usingCache = false;

  @observable
  Failure? failure;

  @action
  Future<void> load() async {
    isLoading = true;
    failure = null;
    final res = await remote.load();
    if (res.isRight) {
      own = res.right;
      usingCache = false;
      await cache.put(cacheKey, [for (final s in own) s.toJson()]);
    } else if (canServeCache(res.left) && await _readCache()) {
      usingCache = true;
    } else {
      // 4xx: доступ мог пропасть — старое не показываем.
      own = const [];
      usingCache = false;
      failure = res.left;
    }
    isLoading = false;
  }

  Future<bool> _readCache() async {
    final cached = await cache.read(cacheKey);
    if (cached is! List) return false;
    try {
      own = [
        for (final s in cached)
          ItemSetEntity.fromJson(Map<String, dynamic>.from(s as Map)),
      ];
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Выход из аккаунта: наборы прошлого пользователя не показываем.
  @action
  void reset() {
    own = const [];
    usingCache = false;
    failure = null;
  }

  /// [id] == null — новый набор.
  @action
  Future<Either<Failure, Success>> save({
    String? id,
    required String name,
    required String? familyId,
    required List<ItemSetLine> lines,
  }) async {
    final Either<Failure, Success> res = id == null
        ? (await remote.create(
            name: name,
            familyId: familyId,
            lines: lines,
          )).map((_) => const ServerSuccess())
        : await remote.update(id: id, name: name, lines: lines);
    if (res.isRight) await load();
    return res;
  }

  @action
  Future<Either<Failure, Success>> delete(String id) async {
    final res = await remote.delete(id);
    if (res.isRight) {
      own = [
        for (final s in own)
          if (s.id != id) s,
      ];
    }
    return res;
  }

  /// Добавляет [lines] в список одним запросом.
  Future<Either<Failure, Success>> apply({
    required String listId,
    required List<ItemSetLine> lines,
    required bool builtin,
  }) async {
    final res = await remote.addToList(listId: listId, lines: lines);
    if (res.isRight) {
      AnalyticsService.instance.logItemSetApplied(
        items: lines.length,
        builtin: builtin,
      );
    }
    return res;
  }
}
