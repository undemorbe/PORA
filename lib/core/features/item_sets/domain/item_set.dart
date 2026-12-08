import 'package:equatable/equatable.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/domain/quick_add.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';

/// Товар набора.
class ItemSetLine extends Equatable {
  const ItemSetLine({
    required this.name,
    required this.section,
    required this.quantity,
    required this.unit,
  });

  final String name;
  final String section;
  final int quantity;
  final String unit;

  /// Строка быстрого добавления: «Молоко 2 л, Хлеб» → товары.
  static List<ItemSetLine> parse(String text) => [
    for (final item in QuickAdd.parse(text))
      ItemSetLine(
        name: item.name,
        section: item.section,
        quantity: item.quantity,
        unit: item.unit,
      ),
  ];

  /// Некупленные товары списка.
  static List<ItemSetLine> fromProducts(Iterable<ProductEntity> products) => [
    for (final p in products)
      if (!p.checked)
        ItemSetLine(
          name: p.name,
          section: p.section,
          quantity: p.quantity,
          unit: p.unit,
        ),
  ];

  /// Обратно в строку для редактора; «1 шт» не пишется.
  static String toText(List<ItemSetLine> lines) => lines
      .map(
        (l) => l.quantity == 1 && l.unit == AddItemDefaults.defaultUnit
            ? l.name
            : '${l.name} ${l.quantity} ${l.unit}',
      )
      .join(', ');

  factory ItemSetLine.fromJson(Map<String, dynamic> json) => ItemSetLine(
    name: json['name'] as String,
    section: json['section'] as String? ?? '',
    quantity: (json['quantity'] as num).round(),
    unit: json['unit'] as String,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'section': section,
    'quantity': quantity,
    'unit': unit,
  };

  @override
  List<Object?> get props => [name, section, quantity, unit];
}

/// Готовый набор: свой (с сервера) или встроенный.
class ItemSetEntity extends Equatable {
  const ItemSetEntity({
    required this.id,
    required this.name,
    required this.lines,
    this.familyId,
    this.builtin = false,
  });

  /// Встроенный набор из строки быстрого добавления.
  factory ItemSetEntity.fromText({
    required String id,
    required String name,
    required String text,
  }) => ItemSetEntity(
    id: id,
    name: name,
    lines: ItemSetLine.parse(text),
    builtin: true,
  );

  final String id;
  final String name;
  final List<ItemSetLine> lines;

  /// `null` — личный набор.
  final String? familyId;
  final bool builtin;

  /// Номера товаров, которые уже ждут покупки в [products].
  Set<int> alreadyToBuy(Iterable<ProductEntity> products) {
    final toBuy = {
      for (final p in products)
        if (!p.checked) _key(p.name),
    };
    return {
      for (var i = 0; i < lines.length; i++)
        if (toBuy.contains(_key(lines[i].name))) i,
    };
  }

  static String _key(String name) => name.trim().toLowerCase();

  factory ItemSetEntity.fromJson(Map<String, dynamic> json) => ItemSetEntity(
    id: json['id'] as String,
    name: json['name'] as String,
    familyId: json['family-id'] as String?,
    lines: [
      for (final l in json['items'] as List? ?? const [])
        ItemSetLine.fromJson(Map<String, dynamic>.from(l as Map)),
    ],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'family-id': ?familyId,
    'items': [for (final l in lines) l.toJson()],
  };

  @override
  List<Object?> get props => [id, name, lines, familyId, builtin];
}
