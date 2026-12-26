import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/widgets/group_tile.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/internal/widgets/pora_menu.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/pora_harness.dart';

void main() {
  GroupEntity group(String name, {String? familyId}) => GroupEntity(
    familyId: familyId,
    list: ListModel.fromJson(
      listJson([itemJson('1', 'Молоко')], id: 'l-1', name: name),
    ),
  );

  Future<void> pumpTile(
    WidgetTester t,
    GroupEntity g, {
    List<PoraMenuAction> actions = const [],
  }) => pumpScreen(
    t,
    Scaffold(
      body: Center(
        child: SizedBox(
          width: 140,
          child: GroupTile(group: g, onOpen: () {}, actions: actions),
        ),
      ),
    ),
  );

  testWidgets('personal list shows the person icon', (t) async {
    await pumpTile(t, group('Дом'));
    expect(find.byIcon(PhosphorIconsBold.user), findsOneWidget);
  });

  testWidgets('shared list has no person icon', (t) async {
    await pumpTile(t, group('Дом', familyId: 'f-1'));
    expect(find.byIcon(PhosphorIconsBold.user), findsNothing);
  });

  testWidgets('long personal name is ellipsized without overflow', (t) async {
    await pumpTile(t, group('Очень длинное название списка для дачи и гаража'));
    expect(t.takeException(), isNull);
    final name = t.widget<Text>(
      find.text('Очень длинное название списка для дачи и гаража'),
    );
    expect(name.overflow, TextOverflow.ellipsis);
  });

  testWidgets('dots and long press open the same menu', (t) async {
    final calls = <String>[];
    await pumpTile(
      t,
      group('Дом'),
      actions: [
        PoraMenuAction(
          icon: PhosphorIconsRegular.plus,
          label: 'Добавить',
          onTap: () => calls.add('add'),
        ),
        PoraMenuAction(
          icon: PhosphorIconsRegular.trash,
          label: 'Удалить',
          danger: true,
          onTap: () => calls.add('delete'),
        ),
      ],
    );
    await t.tap(find.byIcon(PhosphorIconsBold.dotsThree));
    await t.pumpAndSettle();
    expect(find.byIcon(PhosphorIconsRegular.trash), findsOne);
    await t.tap(find.text('Добавить'));
    await t.pumpAndSettle();

    await t.longPress(find.byType(InkWell).first);
    await t.pumpAndSettle();
    await t.tap(find.text('Удалить'));
    await t.pumpAndSettle();
    expect(calls, ['add', 'delete']);
  });

  testWidgets('no actions — no dots', (t) async {
    await pumpTile(t, group('Дом'));
    expect(find.byIcon(PhosphorIconsBold.dotsThree), findsNothing);
  });
}
