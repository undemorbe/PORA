import 'dart:async';

import 'package:pora/core/internal/errors/failure.dart';
import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/domain/entity/lists/list_section.dart';
import 'package:pora/core/features/lists/domain/entity/lists/lists.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/usecase/get_list_data.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/domain/quick_add.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/mark_item_bought.dart';
import 'package:pora/core/internal/cache/cache_keys.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/cache/list_cache_patcher.dart';
import 'package:pora/core/internal/cache/offline_policy.dart';
import 'package:pora/core/internal/errors/success.dart';
part 'lists_store.g.dart';

class ListStore = _ListStoreBase with _$ListStore;

abstract class _ListStoreBase with Store {
  final getIt = GetIt.I;

  @observable
  ListEntity? list;

  @observable
  bool isLoading = false;

  @observable
  bool? isSuccess;

  @observable
  Failure? failure;

  @observable
  bool? isSelfUpdated;

  Timer? _selfUpdateTimer;
  bool _refreshDeferred = false;

  /// Список изменился на сервере. `true` — пользователь только что отмечал
  /// товар, и список загрузится сам, когда закроется это окно.
  bool deferRefresh() {
    if (isSelfUpdated != true) return false;
    return _refreshDeferred = true;
  }

  /// True когда contract показывает данные из cache (offline read).
  @observable
  bool usingCache = false;

  /// Последняя write-операция ушла в offline-очередь. Остаётся true, пока
  /// следующая не дойдёт до сервера — так серия офлайн-тапов даёт один
  /// snackbar (reaction срабатывает только на переходе false→true).
  @observable
  bool lastWriteQueued = false;

  /// Локальный поиск по продуктам concrete list.
  @observable
  String query = '';

  /// Все товары списка, включая купленные.
  Iterable<ProductEntity> get items =>
      list?.sections.expand((s) => s.items) ?? const [];

  /// Что осталось купить, в порядке разделов магазина.
  @computed
  List<ProductEntity> get toBuy => [
    for (final p in items)
      if (!p.checked) p,
  ];

  /// Плитки экрана: сначала несделанное, купленное — в конце.
  @computed
  List<ProductEntity> get tiles {
    final q = query.trim().toLowerCase();
    final found = items.where((p) => p.name.toLowerCase().contains(q));
    return [
      ...found.where((p) => !p.checked),
      ...found.where((p) => p.checked),
    ];
  }

  /// Уникальные участники, засветившиеся в текущем list (сборка из
  /// `product.addedBy`). Fallback для случая когда members не пришли
  /// аргументом (deeplink).
  @computed
  List<MemberEntity> get derivedMembers {
    final sections = list?.sections;
    if (sections == null) return const [];
    final byId = <String, MemberEntity>{};
    for (final s in sections) {
      for (final p in s.items) {
        final by = p.addedBy;
        if (by == null) continue;
        byId.putIfAbsent(by.id, () => by);
      }
    }
    return byId.values.toList();
  }

  /// Очередь доехала до сервера — сбрасываем флаг, чтобы следующая
  /// офлайн-запись снова дала snackbar (reaction ловит только false→true).
  @action
  void clearQueuedFlag() => lastWriteQueued = false;

  @action
  void setQuery(String value) => query = value;

  @action
  void clearQuery() => query = '';

  @action
  Future<void> getConcreteList({required String lid}) async {
    isSuccess = null;
    failure = null;
    isLoading = true;

    final response = await getIt<GetConcreteListUseCase>().call(lid: lid);
    isLoading = false;
    if (response.isRight) {
      isSuccess = true;
      list = response.right;
      usingCache = false;
      // Write-through cache — открытый список доступен offline.
      final asModel = _asListModel(response.right);
      if (asModel != null) {
        // Через очередь патчера — не гоняемся с офлайн-патчами товаров.
        await getIt<ListCachePatcher>().writeSnapshot(
          CacheKeys.listContent(lid),
          asModel.toJson(),
        );
      }
    } else {
      // Кэш отдаём только при проблемах с доступностью, не при 4xx.
      if (canServeCache(response.left)) {
        final cached = await HiveJsonCache.read(CacheKeys.listContent(lid));
        if (cached is Map<String, dynamic>) {
          try {
            list = ListModel.fromJson(cached);
            isSuccess = true;
            usingCache = true;
            return;
          } catch (_) {}
        }
      }
      isSuccess = false;
      failure = response.left;
    }
  }

  ListModel? _asListModel(ListEntity e) {
    if (e is ListModel) return e;
    // Fallback — ручное построение из entity полей (sections могут быть entity).
    return null;
  }

  @action
  Future<bool> toggleItemBought({required String itemId}) async {
    // Окно, в котором WS-события не перезагружают список сразу: ответ мог бы
    // откатить отметку. Повторный тап продлевает окно.
    isSelfUpdated = true;
    _selfUpdateTimer?.cancel();
    _selfUpdateTimer = Timer(const Duration(seconds: 2), () {
      isSelfUpdated = false;
      final lid = list?.id;
      if (!_refreshDeferred || lid == null) return;
      _refreshDeferred = false;
      unawaited(getConcreteList(lid: lid));
    });
    final cur = list;
    if (cur == null) return false;
    ProductEntity? found;
    for (final s in cur.sections) {
      for (final p in s.items) {
        if (p.id == itemId) {
          found = p;
          break;
        }
      }
      if (found != null) break;
    }
    if (found == null) return false;
    final target = !found.checked;
    _patchItem(itemId, checked: target);
    final res = await getIt<MarkItemBoughtUseCase>().call(
      itemId: itemId,
      checked: target,
      name: found.name,
    );
    if (res.isRight) {
      lastWriteQueued = res.right is QueuedSuccess;
      return true;
    }
    _patchItem(itemId, checked: !target);
    failure = res.left;
    return false;
  }

  void _patchItem(String itemId, {required bool checked}) {
    final cur = list;
    if (cur == null) return;
    final newSections = cur.sections.map((s) {
      final items = s.items.map((p) {
        if (p.id != itemId) return p;
        return _CheckedProduct(p, checked: checked);
      }).toList();
      return _FilteredSection(name: s.name, items: items);
    }).toList();
    list = _ConcreteList(id: cur.id, name: cur.name, sections: newSections);
  }

  /// Добавляет всё, что введено в строку («молоко 2 л, хлеб»), и перечитывает
  /// список. Возвращает то, что добавить не вышло, — UI вернёт это в поле.
  @action
  Future<List<QuickAddItem>> quickAdd({
    required String lid,
    required String input,
  }) async {
    final failed = <QuickAddItem>[];
    Failure? refused;
    for (final item in QuickAdd.parse(input)) {
      final res = await getIt<AddItemUseCase>().call(
        listId: lid,
        name: item.name,
        section: item.section,
        quantity: item.quantity,
        unit: item.unit,
        priority: AddItemDefaults.priorityLow,
        urgent: false,
        remindEveryDays: null,
      );
      if (res.isLeft) {
        refused = res.left;
        failed.add(item);
      }
    }
    await getConcreteList(lid: lid);
    if (refused != null) failure = refused;
    return failed;
  }
}

class _FilteredSection extends ListSectionEntity {
  const _FilteredSection({required super.name, required super.items});
}

class _ConcreteList extends ListEntity {
  const _ConcreteList({
    required super.id,
    required super.name,
    required super.sections,
  });
}

class _CheckedProduct extends ProductEntity {
  _CheckedProduct(ProductEntity src, {required super.checked})
    : super(
        name: src.name,
        id: src.id,
        section: src.section,
        quantity: src.quantity,
        unit: src.unit,
        priority: src.priority,
        urgent: src.urgent,
        remindEveryDay: src.remindEveryDay,
        addedBy: src.addedBy,
      );
}
