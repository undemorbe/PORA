import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';

import '../helpers/fake_repositories.dart';

void main() {
  late Directory tmp;
  late FakeItemSets remote;
  late ItemSetsStore store;
  const tea = ItemSetLine(name: 'Чай', section: '', quantity: 1, unit: 'шт');

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('pora_sets');
    Hive.init(tmp.path);
    GetIt.I.registerSingleton(ConnectivityStore());
    remote = FakeItemSets()
      ..sets = [
        const ItemSetEntity(id: 's1', name: 'Дом', lines: [tea]),
      ];
    store = ItemSetsStore(remote: remote);
  });

  tearDown(() async {
    await GetIt.I.reset();
    await Hive.close();
    tmp.deleteSync(recursive: true);
  });

  test('loads, then serves the cache when the server is unreachable', () async {
    await store.load();
    expect(store.own.map((s) => s.id), ['s1']);
    expect(store.usingCache, isFalse);

    remote.failure = const NetworkFailure();
    final again = ItemSetsStore(remote: remote);
    await again.load();
    expect(again.own.map((s) => s.id), ['s1']);
    expect(again.usingCache, isTrue);
    expect(again.failure, isNull);
  });

  test(
    'a 403 does not fall back to the cache and drops what was shown',
    () async {
      await store.load();
      remote.failure = const ApiFailure(
        code: ApiErrorCode.forbidden,
        message: '',
        statusCode: 403,
      );
      await store.load();
      expect(store.own, isEmpty);
      expect(store.failure, isNotNull);
    },
  );

  test('reset forgets the previous user', () async {
    await store.load();
    store.reset();
    expect(store.own, isEmpty);
    expect(store.usingCache, isFalse);
  });

  test(
    'save creates and edits, delete removes, apply adds to the list',
    () async {
      await store.load();
      final created = await store.save(
        name: 'Новый',
        familyId: 'f',
        lines: [tea],
      );
      expect(created.isRight, isTrue);
      expect(store.own.first.familyId, 'f');

      await store.save(
        id: 'new',
        name: 'Ужин',
        familyId: 'f',
        lines: [tea, tea],
      );
      expect(store.own.first.name, 'Ужин');
      expect(store.own.first.lines, hasLength(2));

      expect((await store.delete('s1')).isRight, isTrue);
      expect(store.own.map((s) => s.id), ['new']);

      final applied = await store.apply(
        listId: 'l-1',
        lines: [tea],
        builtin: true,
      );
      expect(applied.isRight, isTrue);
      expect(remote.added.single.$1, 'l-1');
    },
  );

  test('failures are returned and change nothing', () async {
    await store.load();
    remote.failure = const ApiFailure(
      code: ApiErrorCode.itemSetLimitReached,
      message: '',
      statusCode: 409,
    );
    final res = await store.save(name: 'Лишний', familyId: null, lines: [tea]);
    expect((res.left as ApiFailure).code, ApiErrorCode.itemSetLimitReached);
    expect((await store.delete('s1')).isLeft, isTrue);
    expect(store.own.map((s) => s.id), ['s1']);
  });
}
