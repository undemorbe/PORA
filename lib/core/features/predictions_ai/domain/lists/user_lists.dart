import 'package:pora/core/features/groups/domain/usecase/get_user_groups.dart';
import 'package:pora/core/features/lists/domain/entity/lists/lists.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/usecase/get_list_data.dart';

/// Списки пользователя, какими их видит AI. Вместо id модель получает
/// короткие ссылки («L1», «L1-3»): выдумать чужой id она не может.
class UserLists {
  UserLists(List<ListEntity> lists)
    : lists = lists.take(maxLists).toList(growable: false);

  static const maxLists = 15;
  static const maxItems = 60;

  final List<ListEntity> lists;

  late final List<List<ProductEntity>> _items = [
    for (final list in lists)
      [for (final section in list.sections) ...section.items],
  ];

  Iterable<ProductEntity> get products => _items.expand((items) => items);

  late final Map<String, ListEntity> _listRefs = {
    for (final (i, list) in lists.indexed) 'L${i + 1}': list,
  };

  late final Map<String, ({ListEntity list, ProductEntity product})> _itemRefs =
      {
        for (final (i, items) in _items.indexed)
          for (final (j, item) in items.take(maxItems).indexed)
            'L${i + 1}-${j + 1}': (list: lists[i], product: item),
      };

  ListEntity? list(Object? ref) => _listRefs['$ref'.trim().toUpperCase()];

  ({ListEntity list, ProductEntity product})? item(Object? ref) =>
      _itemRefs['$ref'.trim().toUpperCase()];

  /// По строке на список и товар.
  late final String prompt = [
    for (final MapEntry(key: ref, value: list) in _listRefs.entries) ...[
      '$ref ${clean(list.name)}',
      for (final MapEntry(key: itemRef, value: item) in _itemRefs.entries)
        if (itemRef.startsWith('$ref-')) '  $itemRef ${describe(item.product)}',
    ],
  ].join('\n');

  static String describe(ProductEntity item) => [
    clean(item.name),
    if (item.quantity > 0) '${item.quantity} ${clean(item.unit)}'.trim(),
    if (item.checked) '[bought]',
  ].join(' ');

  /// Названия пишут и другие участники семьи: без переносов и тегов они не
  /// могут притвориться частью инструкций.
  static String clean(String text) {
    final line = text.replaceAll(RegExp(r'[\s<>]+'), ' ').trim();
    return line.length <= 80 ? line : String.fromCharCodes(line.runes.take(80));
  }
}

/// Загружает списки с товарами. `null` — сервер не ответил.
class LoadUserListsUseCase {
  const LoadUserListsUseCase({required this.groups, required this.list});

  final GetUserGroupsUseCase groups;
  final GetConcreteListUseCase list;

  Future<UserLists?> call() async {
    final res = await groups();
    if (res.isLeft) return null;
    return UserLists(
      await Future.wait([
        for (final group in res.right.groups.take(UserLists.maxLists))
          // В обзоре нет количества; если список не загрузился, хватит и его.
          list(lid: group.list.id)
              .then((r) => r.isRight ? r.right : group.list),
      ]),
    );
  }
}
