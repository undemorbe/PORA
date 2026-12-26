// Логика приложения, которая нужна сайту сразу: каталог товаров, быстрый ввод,
// разбор кода приглашения, правила пароля. Собирается в src/generated/core.js (npm run sync).
import 'dart:convert';
import 'dart:js_interop';

import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/domain/quick_add.dart';
import 'package:pora/core/features/auth_and_validation/domain/password_rules.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';

extension type PoraCore._(JSObject _) implements JSObject {
  external PoraCore({
    JSFunction matchProduct,
    JSFunction productKey,
    JSFunction knowsProduct,
    JSFunction learnProduct,
    JSFunction quickAdd,
    JSFunction inviteCode,
    JSFunction checkLogin,
    JSFunction checkPassword,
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
    'known': kind != ProductCatalog.fallback,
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

bool _checkLogin(String login) => PasswordRules.checkLogin(login) == null;

/// Имя [PasswordIssue]; `null` — пароль подходит.
String? _checkPassword(String password, String login) =>
    PasswordRules.checkPassword(password, login: login)?.name;

void main() {
  _poraCore = PoraCore(
    matchProduct: _matchProduct.toJS,
    productKey: ProductCatalog.keyOf.toJS,
    knowsProduct: ProductCatalog.knows.toJS,
    learnProduct: ProductCatalog.learn.toJS,
    quickAdd: _quickAdd.toJS,
    inviteCode: parseInviteCode.toJS,
    checkLogin: _checkLogin.toJS,
    checkPassword: _checkPassword.toJS,
    defaults: jsonEncode({
      'units': AddItemDefaults.units,
      'sections': AddItemDefaults.sections,
      'section': AddItemDefaults.defaultSection,
      'remindDaysMin': AddItemDefaults.remindDaysMin,
      'remindDaysMax': AddItemDefaults.remindDaysMax,
    }),
  );
}
