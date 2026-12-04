import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import 'dart:io';

import 'package:pora/core/features/item_detail/domain/item_draft.dart';
import 'package:pora/core/features/item_detail/presentation/store/item_details_store.dart';
import 'package:pora/core/features/lists/domain/added_items.dart';
import 'package:pora/core/features/lists/domain/shop_queue.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/pora_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;
  late FakeShop shop;
  late ListStore store;

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('pora_list_store');
    Hive.init(tmp.path);
    shop = FakeShop([
      itemJson('milk', 'Молоко', remind: 3),
      itemJson('bread', 'Хлеб', checked: true),
      itemJson('eggs', 'Яйца'),
    ]);
    registerShop(shop);
    store = ListStore();
    await store.getConcreteList(lid: 'l-1');
  });

  tearDown(() async {
    await GetIt.I.reset();
    await Hive.close();
    tmp.deleteSync(recursive: true);
  });

  List<String> ids(Iterable<dynamic> items) => [
    for (final p in items) p.id as String,
  ];

  test('bought tiles go last, search filters by name', () {
    expect(ids(store.tiles), ['milk', 'eggs', 'bread']);
    expect(ids(store.toBuy), ['milk', 'eggs']);
    store.setQuery(' ЯЙ ');
    expect(ids(store.tiles), ['eggs']);
    expect(ids(store.toBuy), ['milk', 'eggs']);
  });

  test('toggle moves the item, a failed write rolls back', () async {
    expect(await store.toggleItemBought(itemId: 'milk'), isTrue);
    expect(ids(store.toBuy), ['eggs']);
    shop.failing.add('eggs');
    expect(await store.toggleItemBought(itemId: 'eggs'), isFalse);
    expect(ids(store.toBuy), ['eggs']);
  });

  test('quickAdd adds everything it can and returns the rest', () async {
    shop.failing.add('Сыр');
    final failed = await store.quickAdd(
      lid: 'l-1',
      input: 'кефир 2 л, сыр 300 г',
    );
    expect(failed.map((i) => i.source), ['сыр 300 г']);
    final added = store.toBuy.last;
    expect((added.name, added.quantity, added.unit), ('Кефир', 2, 'л'));
  });

  test('shop queue: postponed goes last, vanished items are skipped', () {
    final queue = ShopQueue()..postpone('milk');
    expect(ids(queue.order(store.toBuy)), ['eggs', 'milk']);
    queue.postpone('eggs');
    expect(ids(queue.order(store.toBuy)), ['milk', 'eggs']);
    expect(ids(queue.order(store.toBuy.skip(1).toList())), ['eggs']);
  });

  test('item draft: steps, limits and change tracking', () {
    final draft = ItemDraft(store.toBuy.first);
    expect(draft.isChanged, isFalse);
    draft.decrement();
    expect(draft.quantity, 1);
    draft.increment();
    expect((draft.quantity, draft.isChanged), (2, true));
    draft
      ..unit = 'г'
      ..quantity = 100
      ..decrement();
    expect(draft.quantity, 100);
    draft
      ..increment()
      ..toggleRemind(false);
    expect((draft.quantity, draft.remindDays), (200, null));
  });

  test(
    'turning the reminder off is sent as null, omitting it is not',
    () async {
      final item = ItemDetailsStore(itemId: 'milk');
      await item.load();
      await item.save(quantity: 2);
      expect(shop.updates, {'quantity': 2, 'remind': 3});
      await item.save(clearRemind: true);
      expect(shop.updates['remind'], isNull);
    },
  );

  test('added items: only new ones that are still to buy', () async {
    final added = AddedItems(store.items);
    await store.toggleItemBought(itemId: 'bread');
    added.update(store.items);
    expect(added.names, isEmpty);

    shop.items = [
      ...shop.items,
      itemJson('cheese', 'Сыр'),
      itemJson('tea', 'Чай', checked: true),
    ];
    await store.getConcreteList(lid: 'l-1');
    added.update(store.items);
    expect(added.names, ['Сыр']);

    added.clear();
    added.update(store.items);
    expect(added.names, isEmpty);
  });

  test('family changes right after a toggle load once, later', () async {
    expect(store.deferRefresh(), isFalse);
    await store.toggleItemBought(itemId: 'milk');
    shop.items = [...shop.items, itemJson('cheese', 'Сыр')];
    final before = shop.loads;

    expect(store.deferRefresh(), isTrue);
    expect(store.deferRefresh(), isTrue);
    expect(shop.loads, before);

    await Future<void>.delayed(const Duration(milliseconds: 2300));
    expect(shop.loads, before + 1);
    expect(ids(store.toBuy), ['eggs', 'cheese']);
    expect(store.deferRefresh(), isFalse);
  });
}
