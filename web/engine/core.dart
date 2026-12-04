// Логика приложения, которая нужна сайту сразу: каталог товаров, быстрый ввод,
// разбор кода приглашения. Собирается в src/generated/core.js (npm run sync).
import 'dart:convert';
import 'dart:js_interop';

import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/domain/quick_add.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';

extension type PoraCore._(JSObject _) implements JSObject {
  external PoraCore({
    JSFunction matchProduct,
    JSFunction quickAdd,
    JSFunction inviteCode,
    String defaults,
  });
}

@JS('poraCore')
external set _poraCore(PoraCore value);

String _matchProduct(String name) {
  final kind = ProductCatalog.match(name);
  final tint = (kind.tint & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  return jsonEncode({
    'art': kind.art,
    'tint': '#$tint',
    'section': kind.section,
  });
}

String _quickAdd(String input) => jsonEncode([
  for (final item in QuickAdd.parse(input))
    {
      'source': item.source,
      'name': item.name,
      'quantity': item.quantity,
      'unit': item.unit,
      'section': item.section,
    },
]);

void main() {
  _poraCore = PoraCore(
    matchProduct: _matchProduct.toJS,
    quickAdd: _quickAdd.toJS,
    inviteCode: parseInviteCode.toJS,
    defaults: jsonEncode({
      'units': AddItemDefaults.units,
      'sections': AddItemDefaults.sections,
      'section': AddItemDefaults.defaultSection,
      'remindDaysMin': AddItemDefaults.remindDaysMin,
      'remindDaysMax': AddItemDefaults.remindDaysMax,
    }),
  );
}
