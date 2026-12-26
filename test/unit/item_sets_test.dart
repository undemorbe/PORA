import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/item_sets/domain/builtin_item_sets.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/lists/data/models/lists/list_model.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

import '../helpers/fake_repositories.dart';

Iterable<ProductEntity> _products(List<Map<String, dynamic>> items) =>
    ListModel.fromJson(listJson(items)).sections.expand((s) => s.items);

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('builtin sets parse in ${locale.languageCode}', () async {
      final l = await AppLocalizations.delegate.load(locale);
      final sets = BuiltinItemSets.all(l);
      expect(sets, hasLength(5));
      expect(sets.map((s) => s.id).toSet(), hasLength(5));
      for (final set in sets) {
        expect(set.builtin, isTrue);
        expect(set.name.trim(), isNotEmpty);
        expect(set.lines.length, inInclusiveRange(4, 8), reason: set.name);
        for (final line in set.lines) {
          expect(line.name.trim(), isNotEmpty, reason: set.name);
          expect(line.name, isNot(matches(RegExp(r'\d'))), reason: line.name);
          expect(line.quantity, greaterThan(0));
        }
      }
    });
  }

  test('amounts in built-in sets become quantity and unit', () async {
    final l = await AppLocalizations.delegate.load(const Locale('ru'));
    final bbq = BuiltinItemSets.all(l).first;
    expect(bbq.lines.take(3).map((x) => (x.name, x.quantity, x.unit)), [
      ('Мясо', 1, 'кг'),
      ('Лук', 500, 'г'),
      ('Уголь', 1, 'уп'),
    ]);
  });

  test('lines already to buy are found by name, ignoring case and spaces', () {
    final products = _products([
      itemJson('1', 'Лук'),
      itemJson('2', 'Мясо', checked: true),
    ]);
    final set = ItemSetEntity.fromText(
      id: 'b',
      name: 'Шашлыки',
      text: 'Мясо 1 кг, лук , Уголь',
    );
    expect(set.alreadyToBuy(products), {1});
  });

  test('a list becomes set lines with amounts, bought items skipped', () {
    final lines = ItemSetLine.fromProducts(
      _products([
        itemJson('1', 'Молоко', quantity: 2, unit: 'л'),
        itemJson('2', 'Хлеб', checked: true),
        itemJson('3', 'Сыр'),
      ]),
    );
    expect(lines.map((l) => (l.name, l.quantity, l.unit)), [
      ('Молоко', 2, 'л'),
      ('Сыр', 1, 'шт'),
    ]);
    expect(ItemSetLine.toText(lines), 'Молоко 2 л, Сыр');
    expect(
      ItemSetLine.parse(ItemSetLine.toText(lines))
          .map((l) => (l.name, l.quantity, l.unit)),
      [('Молоко', 2, 'л'), ('Сыр', 1, 'шт')],
    );
  });

  test('json round trip keeps family and lines; quantity is rounded', () {
    const set = ItemSetEntity(
      id: 's',
      name: 'Дом',
      familyId: 'f',
      lines: [
        ItemSetLine(name: 'Чай', section: 'Бакалея', quantity: 1, unit: 'уп'),
      ],
    );
    expect(ItemSetEntity.fromJson(set.toJson()), set);
    expect(set.toJson().containsKey('family-id'), isTrue);

    final personal = ItemSetEntity.fromJson({
      'id': 'p',
      'name': 'Мой',
      'items': [
        {'name': 'Мука', 'quantity': 1.6, 'unit': 'кг'},
      ],
    });
    expect(personal.familyId, isNull);
    expect(personal.toJson().containsKey('family-id'), isFalse);
    expect(personal.lines.single.quantity, 2);
    expect(personal.lines.single.section, '');
  });
}
