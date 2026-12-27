import 'package:pora/core/features/item_sets/data/item_sets_remote.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_store.dart';
import 'package:pora/core/features/item_detail/domain/repository/items_repository.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/domain/entity/lists/lists.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/repository/lists_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

Map<String, dynamic> itemJson(
  String id,
  String name, {
  int quantity = 1,
  String unit = 'шт',
  bool checked = false,
  bool urgent = false,
  int? remind,
}) => {
  'id': id,
  'name': name,
  'section': 'Молочное',
  'quantity': quantity,
  'unit': unit,
  'priority': 1,
  'urgent': urgent,
  'checked': checked,
  'remind-every-days': remind,
};

Map<String, dynamic> listJson(
  List<Map<String, dynamic>> items, {
  String id = 'l-1',
  String name = 'Продукты',
}) => {
  'id': id,
  'name': name,
  'sections': [
    {'name': 'Молочное', 'items': items},
  ],
};

/// Список и товары в памяти; [failing] — имена и id, запись которых падает.
class FakeShop implements ItemsRepository, ListsRepository {
  FakeShop(this.items);

  List<Map<String, dynamic>> items;
  final failing = <String>{};
  final created = <String>[];
  final updates = <String, Object?>{};
  int loads = 0;
  Either<Failure, int> tripResult = Right(1);

  /// Получатели уведомлений о товаре; `null` — вся семья.
  final notified = <List<String>?>[];

  @override
  Future<Either<Failure, Success>> notify({
    required String itemId,
    required List<String>? to,
    required String message,
  }) async {
    notified.add(to);
    return Right(const ServerSuccess());
  }

  @override
  Future<Either<Failure, int>> startShoppingTrip({required String lid}) async =>
      tripResult;

  @override
  Future<Either<Failure, ListEntity>> getList({required String lid}) async {
    loads++;
    return Right(ListModel.fromJson(listJson(items, id: lid)));
  }

  @override
  Future<Either<Failure, ProductEntity>> getItem({
    required String itemId,
  }) async => Right(
    ListModel.fromJson(listJson(items)).sections
        .expand((s) => s.items)
        .firstWhere((p) => p.id == itemId),
  );

  @override
  Future<Either<Failure, String>> addItem({
    required String listId,
    required String name,
    required String section,
    required int quantity,
    required String unit,
    required int priority,
    required bool urgent,
    required int? remindEveryDays,
  }) async {
    if (failing.contains(name)) return Left(const NetworkFailure());
    final id = 'new-${items.length}';
    items = [...items, itemJson(id, name, quantity: quantity, unit: unit)];
    return Right(id);
  }

  @override
  Future<Either<Failure, Success>> updateItem({
    required String itemId,
    required String name,
    required String section,
    required int quantity,
    required String unit,
    required int priority,
    required bool urgent,
    required bool checked,
    required int? remindEveryDays,
  }) async {
    updates.addAll({'quantity': quantity, 'remind': remindEveryDays});
    return Right(const ServerSuccess());
  }

  @override
  Future<Either<Failure, String>> createList({
    required String name,
    String? fid,
  }) async {
    if (failing.contains(name)) return Left(const NetworkFailure());
    created.add(name);
    return Right('l-new');
  }

  @override
  Future<Either<Failure, Success>> deleteItem({required String itemId}) async {
    if (failing.contains(itemId)) return Left(const NetworkFailure());
    items = items.where((i) => i['id'] != itemId).toList();
    return Right(const ServerSuccess());
  }

  @override
  Future<Either<Failure, Success>> markBought({
    required String itemId,
    required bool checked,
  }) async {
    if (failing.contains(itemId)) return Left(const NetworkFailure());
    items = [
      for (final i in items) i['id'] == itemId ? {...i, 'checked': checked} : i,
    ];
    return Right(const ServerSuccess());
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Наборы в памяти; [failure] — ответ сервера на любой запрос.
class FakeItemSets implements ItemSetsRemote {
  List<ItemSetEntity> sets = [];
  Failure? failure;
  final added = <(String, List<ItemSetLine>)>[];

  Future<Either<Failure, T>> _or<T>(T value) async =>
      failure == null ? Right(value) : Left(failure!);

  @override
  Future<Either<Failure, List<ItemSetEntity>>> load() => _or(sets);

  @override
  Future<Either<Failure, String>> create({
    required String name,
    required String? familyId,
    required List<ItemSetLine> lines,
  }) {
    if (failure == null) {
      sets = [
        ItemSetEntity(id: 'new', name: name, familyId: familyId, lines: lines),
        ...sets,
      ];
    }
    return _or('new');
  }

  @override
  Future<Either<Failure, Success>> update({
    required String id,
    required String name,
    required List<ItemSetLine> lines,
  }) {
    if (failure == null) {
      sets = [
        for (final s in sets)
          s.id == id
              ? ItemSetEntity(
                  id: id,
                  name: name,
                  familyId: s.familyId,
                  lines: lines,
                )
              : s,
      ];
    }
    return _or(const ServerSuccess());
  }

  @override
  Future<Either<Failure, Success>> delete(String id) {
    if (failure == null) {
      sets = [
        for (final s in sets)
          if (s.id != id) s,
      ];
    }
    return _or(const ServerSuccess());
  }

  @override
  Future<Either<Failure, Success>> addToList({
    required String listId,
    required List<ItemSetLine> lines,
  }) {
    if (failure == null) added.add((listId, lines));
    return _or(const ServerSuccess());
  }
}

/// Кэш наборов в памяти: Hive в тестовом времени виджет-тестов зависает.
class MemoryItemSetsCache implements ItemSetsCache {
  final data = <String, Object>{};

  @override
  Future<void> put(String key, Object value) async => data[key] = value;

  @override
  Future<dynamic> read(String key) async => data[key];
}
