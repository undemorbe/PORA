import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';

void main() {
  String art(String name) => ProductCatalog.match(name).art;

  test('same product is recognised in every app language and word form', () {
    final milk = art('Молоко');
    for (final name in [
      'молока',
      'МОЛОКО 3,2%',
      'Milk',
      'Milch',
      'Lait',
      '牛奶',
    ]) {
      expect(art(name), milk, reason: name);
    }
  });

  test('product form wins over the raw ingredient', () {
    expect(art('Томатный сок'), art('Сок'));
    expect(art('Томатный сок'), isNot(art('Помидоры')));
  });

  test('unknown, empty and emoji-only names get the fallback', () {
    for (final name in ['Штуковина', '', '   ', '🎉', '123']) {
      expect(ProductCatalog.match(name), ProductCatalog.fallback, reason: name);
    }
  });

  test('every kind has a picture and a known section', () {
    for (final kind in [...ProductCatalog.kinds, ProductCatalog.fallback]) {
      expect(
        File('assets/products3d/${kind.art}.webp').existsSync(),
        isTrue,
        reason: kind.art,
      );
      expect(AddItemDefaults.sections, contains(kind.section));
    }
  });
}
