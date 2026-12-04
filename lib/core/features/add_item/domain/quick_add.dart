import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';

/// Товар, разобранный из строки «Яйца 10 шт».
class QuickAddItem {
  const QuickAddItem({
    required this.source,
    required this.name,
    this.quantity = 1,
    this.unit = AddItemDefaults.defaultUnit,
  });

  /// Исходный текст — возвращаем его в поле, если добавить не вышло.
  final String source;
  final String name;
  final int quantity;
  final String unit;

  String get section => ProductCatalog.match(name).section;
}

abstract class QuickAdd {
  /// Защита от вставленной простыни текста: каждый товар — отдельный запрос.
  static const maxItems = 30;
  static const maxNameLength = 100;

  static const _units = {
    'шт': 'шт|штук|штуки|штука|pcs|pc|stk|stück|pièces|个',
    'кг': 'кг|кило|килограмм|kg|公斤',
    'г': 'г|гр|грамм|g|gr|克',
    'мл': 'мл|ml|毫升',
    'л': 'л|литр|литра|литров|l|升',
    'уп': 'уп|упак|упаковка|упаковки|пачка|пачки|pack|packs|pck|包',
  };

  static final _unitByAlias = {
    for (final e in _units.entries)
      for (final alias in e.value.split('|')) alias: e.key,
  };

  static final _amount = RegExp(
    '(?:^|\\s)(\\d{1,5}(?:[.,]\\d{1,3})?)\\s*'
    '(${(_unitByAlias.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})'
    '\\.?(?=\\s|\$)',
    caseSensitive: false,
    unicode: true,
  );
  static final _trailingCount = RegExp(r'\s[xх×]?\s?(\d{1,2})$');
  // Запятая внутри числа («0,5 кг») — не разделитель.
  static final _separator = RegExp(r'[\n;，、]|,(?!\d)|(?<!\d),');

  /// «молоко 2 л, хлеб» → два товара.
  static List<QuickAddItem> parse(String input) => input
      .split(_separator)
      .map((part) => part.trim().replaceAll(RegExp(r'\s+'), ' '))
      .where((part) => part.isNotEmpty)
      .take(maxItems)
      .map(_parseOne)
      .toList();

  static QuickAddItem _parseOne(String text) {
    final withUnit = _amount.allMatches(text).lastOrNull;
    if (withUnit != null) {
      final amount = _toWhole(
        double.parse(withUnit[1]!.replaceAll(',', '.')),
        _unitByAlias[withUnit[2]!.toLowerCase()]!,
      );
      final name = text.replaceRange(withUnit.start, withUnit.end, '').trim();
      if (amount != null && name.isNotEmpty) {
        return QuickAddItem(
          source: text,
          name: _clean(name),
          quantity: amount.$1,
          unit: amount.$2,
        );
      }
    }
    final count = _trailingCount.firstMatch(text);
    final quantity = int.tryParse(count?[1] ?? '') ?? 0;
    if (count != null && quantity > 0) {
      return QuickAddItem(
        source: text,
        name: _clean(text.substring(0, count.start)),
        quantity: quantity,
      );
    }
    return QuickAddItem(source: text, name: _clean(text));
  }

  /// Количество хранится целым: 0,5 кг → 500 г, 1,5 л → 1500 мл.
  static (int, String)? _toWhole(double value, String unit) {
    if (value <= 0) return null;
    if (value == value.roundToDouble()) return (value.round(), unit);
    return switch (unit) {
      'кг' => ((value * 1000).round(), 'г'),
      'л' => ((value * 1000).round(), 'мл'),
      _ => null,
    };
  }

  static String _clean(String name) {
    final t = name.trim();
    final cut = t.runes.length > maxNameLength
        ? String.fromCharCodes(t.runes.take(maxNameLength))
        : t;
    final first = String.fromCharCode(cut.runes.first);
    return first.toUpperCase() + cut.substring(first.length);
  }
}
