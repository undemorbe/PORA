import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

/// Наборы на сервере и добавление набора в список.
abstract class ItemSetsRemote {
  Future<Either<Failure, List<ItemSetEntity>>> load();

  /// Возвращает ID нового набора.
  Future<Either<Failure, String>> create({
    required String name,
    required String? familyId,
    required List<ItemSetLine> lines,
  });

  Future<Either<Failure, Success>> update({
    required String id,
    required String name,
    required List<ItemSetLine> lines,
  });

  Future<Either<Failure, Success>> delete(String id);

  /// Все товары одним запросом `POST /lists/{lid}/items`.
  Future<Either<Failure, Success>> addToList({
    required String listId,
    required List<ItemSetLine> lines,
  });
}

class ItemSetsRemoteImpl implements ItemSetsRemote {
  const ItemSetsRemoteImpl({required this.apiClient});

  final ApiClient apiClient;

  Future<Either<Failure, T>> _run<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  @override
  Future<Either<Failure, List<ItemSetEntity>>> load() => _run(() async {
    final res = await apiClient.getItemSets();
    final sets = res is Map ? res['sets'] : null;
    if (sets is! List) throw const FormatException('item-sets: no sets');
    return [
      for (final s in sets)
        ItemSetEntity.fromJson(Map<String, dynamic>.from(s as Map)),
    ];
  });

  @override
  Future<Either<Failure, String>> create({
    required String name,
    required String? familyId,
    required List<ItemSetLine> lines,
  }) => _run(() async {
    final res = await apiClient.createItemSet(
      body: {
        'name': name,
        'family-id': ?familyId,
        'items': [for (final l in lines) l.toJson()],
      },
    );
    final id = res is Map ? res['id'] : null;
    if (id is! String) throw const FormatException('item-sets: no id');
    return id;
  });

  @override
  Future<Either<Failure, Success>> update({
    required String id,
    required String name,
    required List<ItemSetLine> lines,
  }) => _run(() async {
    await apiClient.updateItemSet(
      id: id,
      body: {
        'name': name,
        'items': [for (final l in lines) l.toJson()],
      },
    );
    return const ServerSuccess();
  });

  @override
  Future<Either<Failure, Success>> delete(String id) => _run(() async {
    await apiClient.deleteItemSet(id: id);
    return const ServerSuccess();
  });

  @override
  Future<Either<Failure, Success>> addToList({
    required String listId,
    required List<ItemSetLine> lines,
  }) => _run(() async {
    await apiClient.addItems(
      listId: listId,
      body: {
        'items': [
          for (final l in lines)
            {
              ...l.toJson(),
              'priority': AddItemDefaults.priorityLow,
              'urgent': false,
              'checked': false,
            },
        ],
      },
    );
    return const ServerSuccess();
  });
}
