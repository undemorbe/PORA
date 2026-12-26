import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_sheet.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_store.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/pora_harness.dart';

/// Без сети; `recheck` не идёт в плагин — в тестовом времени он не отвечает.
class _Offline extends ConnectivityStore {
  _Offline() {
    online = false;
  }

  @override
  Future<void> recheck() async {}
}

void main() {
  late FakeItemSets remote;

  setUpAll(() async {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    await loadPoraFonts();
  });

  setUp(() {
    registerShop(
      FakeShop([
        itemJson('1', 'Лук'),
        itemJson('2', 'Кофе', checked: true),
        itemJson('3', 'Молоко', quantity: 2, unit: 'л'),
      ]),
    );
    remote = FakeItemSets()
      ..sets = [
        const ItemSetEntity(
          id: 's1',
          name: 'Дача на выходные с друзьями и детьми',
          lines: [
            ItemSetLine(name: 'Уголь', section: '', quantity: 1, unit: 'уп'),
            ItemSetLine(name: 'лук ', section: '', quantity: 1, unit: 'шт'),
          ],
        ),
      ];
    GetIt.I
      ..registerSingleton(ConnectivityStore())
      ..registerSingleton(
        ItemSetsStore(remote: remote, cache: MemoryItemSetsCache()),
      );
  });

  tearDown(() async {
    await GetIt.I.reset();
  });

  Future<ListStore> list(WidgetTester t) async {
    final store = ListStore();
    await t.runAsync(() => store.getConcreteList(lid: 'l-1'));
    return store;
  }

  /// Без pumpAndSettle: индикатор загрузки крутится бесконечно.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  Widget sheet(ListStore store) => Scaffold(
    body: ItemSetsBody(listId: 'l-1', listStore: store),
  );

  for (final (mode, scale, dark) in [
    ('light', 1.0, false),
    ('dark', 1.0, true),
    ('large', 1.6, false),
  ]) {
    testWidgets('sheet and set fit: $mode', (t) async {
      final store = await list(t);
      await pumpScreen(t, sheet(store), textScale: scale, dark: dark);
      await settle(t);
      await shot(t, 'sets-$mode');
      expect(find.text('Дача на выходные с друзьями и детьми'), findsOne);
      expect(find.text('Личный'), findsOne);
      await t.scrollUntilVisible(find.text('Шашлыки'), 200);
      expect(find.text('Шашлыки'), findsOne);

      await t.tap(find.text('Шашлыки'));
      await settle(t);
      await shot(t, 'set-$mode');
      expect(find.text('Уже в списке'), findsOne); // лук ждёт покупки
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a set skips what is already to buy and adds the rest', (
    t,
  ) async {
    final store = await list(t);
    await pumpScreen(t, sheet(store), size: const Size(390, 844));
    await settle(t);
    await t.tap(find.text('Дача на выходные с друзьями и детьми'));
    await settle(t);
    expect(find.text('Уже в списке'), findsOne);
    await t.tap(find.text('Добавить 1'));
    await settle(t);
    expect(remote.added.single.$1, 'l-1');
    expect(remote.added.single.$2.map((l) => l.name), ['Уголь']);
    expect(find.text('Добавлено товаров: 1'), findsOne);
  });

  testWidgets('nothing picked: the add button is disabled', (t) async {
    final store = await list(t);
    await pumpScreen(t, sheet(store), size: const Size(390, 844));
    await settle(t);
    await t.tap(find.text('Дача на выходные с друзьями и детьми'));
    await settle(t);
    await t.tap(find.text('Уголь'));
    await t.pump();
    await t.tap(find.text('Добавить 0'));
    await settle(t);
    expect(remote.added, isEmpty);
  });

  testWidgets('offline: cached sets and a note; adding is blocked', (t) async {
    final store = await list(t);
    await t.runAsync(() => GetIt.I<ItemSetsStore>().load()); // кэш
    remote.failure = const NetworkFailure();
    await GetIt.I.unregister<ConnectivityStore>();
    GetIt.I.registerSingleton<ConnectivityStore>(_Offline());
    await pumpScreen(t, sheet(store), size: const Size(390, 844));
    await settle(t);
    expect(find.text('Дача на выходные с друзьями и детьми'), findsOne);
    expect(find.textContaining('сети', findRichText: true), findsWidgets);
    await t.tap(find.text('Дача на выходные с друзьями и детьми'));
    await settle(t);
    await t.tap(find.text('Добавить 1'));
    await settle(t);
    expect(remote.added, isEmpty);
  });

  testWidgets('long press deletes after confirmation', (t) async {
    final store = await list(t);
    await pumpScreen(t, sheet(store), size: const Size(390, 844));
    await settle(t);
    await t.longPress(find.text('Дача на выходные с друзьями и детьми'));
    await settle(t);
    await t.tap(find.text('Удалить'));
    await settle(t);
    expect(
      find.text('Удалить набор «Дача на выходные с друзьями и детьми»?'),
      findsOne,
    );
    await t.tap(find.text('Удалить').last);
    await settle(t);
    expect(remote.sets, isEmpty);
    expect(find.text('Своих наборов пока нет'), findsOne);
  });

  testWidgets('save the list as a family set', (t) async {
    final store = await list(t);
    await pumpScreen(
      t,
      Scaffold(
        body: ItemSetEditor(
          familyId: 'f',
          initial: ItemSetLine.fromProducts(store.items),
        ),
      ),
      size: const Size(390, 844),
    );
    expect(find.text('Лук, Молоко 2 л'), findsOne); // купленный кофе не попал
    await t.enterText(find.byType(TextField).first, 'Ужин');
    await t.pump();
    await t.tap(find.text('Сохранить'));
    await settle(t);
    expect(remote.sets.first.name, 'Ужин');
    expect(remote.sets.first.familyId, 'f');
    expect(remote.sets.first.lines.map((l) => (l.name, l.quantity, l.unit)), [
      ('Лук', 1, 'шт'),
      ('Молоко', 2, 'л'),
    ]);
  });

  testWidgets('limit reached shows its own message', (t) async {
    remote.failure = const ApiFailure(
      code: ApiErrorCode.itemSetLimitReached,
      message: '',
      statusCode: 409,
    );
    await pumpScreen(
      t,
      const Scaffold(body: ItemSetEditor(familyId: null, initial: [])),
      size: const Size(390, 844),
    );
    await t.enterText(find.byType(TextField).first, 'Лишний');
    await t.enterText(find.byType(TextField).last, 'Чай');
    await t.pump();
    await t.tap(find.text('Сохранить'));
    await settle(t);
    expect(find.text('Наборов уже 50: удалите ненужные'), findsOne);
  });
}
