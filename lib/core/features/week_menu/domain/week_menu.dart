import 'package:equatable/equatable.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/recipe/domain/recipe_units.dart';

enum MealType { breakfast, lunch, dinner }

/// День недели (1 — понедельник) и приём пищи.
typedef MealSlot = ({int day, MealType type});

final List<MealSlot> weekSlots = [
  for (var day = 1; day <= 7; day++)
    for (final type in MealType.values) (day: day, type: type),
];

/// Количество в граммах, миллилитрах или штуках: так продукты из разных блюд
/// можно сложить.
class Amount extends Equatable {
  const Amount(this.value, this.unit);

  final double value;

  /// `г`, `мл` или `шт` — канонические единицы списка покупок.
  final String unit;

  static const _factors = {
    'g': (1.0, 'г'),
    'kg': (1000.0, 'г'),
    'oz': (28.35, 'г'),
    'lb': (453.6, 'г'),
    'ml': (1.0, 'мл'),
    'l': (1000.0, 'мл'),
    'tbsp': (15.0, 'мл'),
    'tsp': (5.0, 'мл'),
    'cup': (250.0, 'мл'),
    'clove': (0.1, 'шт'),
  };

  /// Незнакомая единица — штуки. `null` — количество не указано.
  static Amount? parse(String? quantity, String? unit) {
    final value = RecipeUnits.parseQuantity(quantity);
    if (value == null || value <= 0 || value > 100000) return null;
    final (factor, base) = _factors[RecipeUnits.canonical(unit)] ?? (1.0, 'шт');
    return Amount(value * factor, base);
  }

  @override
  List<Object?> get props => [value, unit];
}

class MenuIngredient extends Equatable {
  const MenuIngredient(this.name, this.amount);

  final String name;

  /// На одну порцию.
  final Amount amount;

  @override
  List<Object?> get props => [name, amount];
}

class MenuMeal extends Equatable {
  const MenuMeal({
    required this.slot,
    required this.title,
    required this.portion,
    required this.ingredients,
  });

  final MealSlot slot;
  final String title;

  /// Вес готовой порции, граммы.
  final int portion;
  final List<MenuIngredient> ingredients;

  static final _part = RegExp(
    r'^(.+?)\s*=\s*([\d.,/\s]+?)\s*(\p{L}*)$',
    unicode: true,
  );

  /// `1|dinner|Паста с курицей|320|курица=120 g;паста=80 g`. Строка вместо
  /// JSON вдвое короче, и обрыв ответа портит только последнее блюдо.
  static MenuMeal? parse(String line) {
    final parts = line.split('|').map((p) => p.trim()).toList();
    if (parts.length != 5) return null;
    final day = int.tryParse(parts[0].replaceAll(RegExp(r'\D'), ''));
    final type = MealType.values.asNameMap()[parts[1].toLowerCase()];
    final portion = RecipeUnits.parseQuantity(parts[3])?.round() ?? 0;
    if (day == null || day < 1 || day > 7 || type == null) return null;
    if (parts[2].isEmpty || portion < 1 || portion > 2000) return null;

    final ingredients = <MenuIngredient>[];
    for (final raw in parts[4].split(';')) {
      if (raw.trim().isEmpty) continue;
      final match = _part.firstMatch(raw.trim());
      final amount = match == null ? null : Amount.parse(match[2], match[3]);
      // Без одного продукта список покупок неполный — блюдо запросим снова.
      if (amount == null) return null;
      ingredients.add(MenuIngredient(match![1]!, amount));
    }
    if (ingredients.isEmpty) return null;
    return MenuMeal(
      slot: (day: day, type: type),
      title: parts[2],
      portion: portion,
      ingredients: ingredients,
    );
  }

  String toLine() {
    const units = {'г': 'g', 'мл': 'ml', 'шт': 'pcs'};
    final items = ingredients.map(
      (i) => '${i.name}=${i.amount.value} ${units[i.amount.unit]}',
    );
    return '${slot.day}|${slot.type.name}|$title|$portion|${items.join(';')}';
  }

  @override
  List<Object?> get props => [slot, title, portion, ingredients];
}

/// Строка покупок на неделю.
class MenuPurchase extends Equatable {
  const MenuPurchase({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.dishes,
    required this.available,
  });

  final String name;
  final int quantity;
  final String unit;

  /// В скольких блюдах используется.
  final int dishes;

  /// Уже куплено или есть в списке.
  final bool available;

  String get key => '$name|$unit';

  @override
  List<Object?> get props => [name, quantity, unit, dishes, available];
}

/// Складывает продукты всех блюд на [servings] порций и вычитает то, что уже
/// есть в списках пользователя ([products]).
List<MenuPurchase> menuPurchases({
  required Iterable<MenuMeal> meals,
  required int servings,
  Iterable<ProductEntity> products = const [],
}) {
  final owned = <String, List<Amount?>>{};
  for (final p in products) {
    (owned[productKey(p.name)] ??= []).add(
      Amount.parse('${p.quantity}', p.unit),
    );
  }

  final needed = <(String, String), ({String name, double sum, int dishes})>{};
  for (final meal in meals) {
    for (final MenuIngredient(:name, :amount) in meal.ingredients) {
      final key = (productKey(name), amount.unit);
      final before = needed[key];
      needed[key] = (
        name: before?.name ?? name,
        sum: (before?.sum ?? 0) + amount.value * servings,
        dishes: (before?.dishes ?? 0) + 1,
      );
    }
  }

  return [
    for (final MapEntry(key: (product, unit), value: need) in needed.entries)
      () {
        final have = owned[product];
        // «Рис, 1 шт» с граммами не сравнить: считаем, что упаковки хватит.
        final enough = have?.any((a) => a?.unit != unit) ?? false;
        final left = enough
            ? 0.0
            : need.sum - (have ?? []).fold(0.0, (sum, a) => sum + a!.value);
        final available = left <= 0.001;
        return MenuPurchase(
          name: need.name,
          quantity: _roundUp(available ? need.sum : left, unit),
          unit: unit,
          dishes: need.dishes,
          available: available,
        );
      }(),
  ];
}

String productKey(String name) =>
    name.trim().toLowerCase().replaceAll('ё', 'е');

/// Вверх до целых штук или десятков граммов; погрешность double не считается.
int _roundUp(double value, String unit) {
  final step = unit == 'шт' ? 1 : 10;
  return (value / step - 0.001).ceil() * step;
}
