import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/brief/domain/entity/brief_product.dart';
import 'package:pora/core/features/lists/data/models/products/product_model.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/week_menu/domain/generate_week_menu.dart';
import 'package:pora/core/features/week_menu/domain/week_menu.dart';
import 'package:pora/core/internal/errors/failure.dart';

import '../helpers/fake_ai.dart';
import '../helpers/fake_repositories.dart';

String line(MealSlot s, {String food = 'рис=80 g'}) =>
    '${s.day}|${s.type.name}|Блюдо ${s.day}|300|$food';

String days(int from, int to, {String food = 'рис=80 g'}) => weekSlots
    .where((s) => s.day >= from && s.day <= to)
    .map((s) => line(s, food: food))
    .join('\n');

void main() {
  group('MenuMeal', () {
    test('parses a line and survives saving', () {
      final meal = MenuMeal.parse(
        '- 1 | dinner | Паста | 320 g | курица=0.12 kg; лук=1/4 pcs; масло=1 tbsp;',
      )!;
      expect(meal.portion, 320);
      expect(meal.ingredients, const [
        MenuIngredient('курица', Amount(120, 'г')),
        MenuIngredient('лук', Amount(0.25, 'шт')),
        MenuIngredient('масло', Amount(15, 'мл')),
      ]);
      expect(MenuMeal.parse(meal.toLine()), meal);
    });

    test('rejects broken and cut off lines', () {
      for (final bad in [
        'Вот ваше меню:',
        '8|dinner|Паста|300|рис=80 g',
        '1|brunch|Паста|300|рис=80 g',
        '1|dinner|Паста||рис=80 g',
        '1|dinner|Паста|300|',
        '1|dinner|Паста|300|рис=80 g;кур',
      ]) {
        expect(MenuMeal.parse(bad), isNull, reason: bad);
      }
    });
  });

  group('menuPurchases', () {
    ProductModel owned(
      String name,
      int quantity,
      String unit, {
      bool checked = true,
    }) => ProductModel.fromJson(
      itemJson(name, name, quantity: quantity, unit: unit, checked: checked),
    );

    List<String> buy(
      String food, {
      int servings = 2,
      List<ProductModel> products = const [],
    }) => [
      for (final p in menuPurchases(
        meals: weekSlots
            .take(3)
            .map((s) => MenuMeal.parse(line(s, food: food))!),
        servings: servings,
        products: products,
      ))
        '${p.available ? 'есть ' : ''}${p.name} ${p.quantity} ${p.unit}',
    ];

    test('sums dishes for all servings and rounds up', () {
      expect(buy('рис=80 g'), ['рис 480 г']);
      expect(buy('рис=81 g', servings: 1), ['рис 250 г']);
      // 0.1 × 3 × 10 = 3.0000000000000004 — это 3 штуки, а не 4.
      expect(buy('лук=0.1 pcs', servings: 10), ['лук 3 шт']);
    });

    test('subtracts products the user already has', () {
      expect(buy('рис=200 g', products: [owned('Рис', 1, 'кг')]), [
        'рис 200 г',
      ]);
      expect(buy('рис=80 g', products: [owned('Рис', 1, 'кг')]), [
        'есть рис 480 г',
      ]);
      // Уже в списке покупок — второй раз не покупаем.
      expect(
        buy('рис=80 g', products: [owned('рис', 500, 'г', checked: false)]),
        ['есть рис 480 г'],
      );
      // Упаковку в граммы не перевести.
      expect(buy('рис=80 g', products: [owned('Рис', 1, 'шт')]), [
        'есть рис 480 г',
      ]);
    });
  });

  group('GenerateWeekMenuUseCase', () {
    Future<(Failure?, List<MenuMeal>)> run(
      FakeAi ai, {
      AiContext context = const AiContext(),
      List<MenuMeal> meals = const [],
    }) async {
      var menu = meals;
      final failure = await GenerateWeekMenuUseCase(repository: ai)(
        languageCode: 'ru',
        cuisine: 'Итальянская',
        products: [
          ProductModel.fromJson(itemJson('1', 'Тыква', checked: true)),
        ],
        context: context,
        meals: meals,
        onProgress: (ready) => menu = ready,
      );
      return (failure, menu);
    }

    test('two parts, the second reuses products of the first', () async {
      final ai = FakeAi([days(1, 4, food: 'нут=80 g'), days(5, 7)]);
      final (failure, menu) = await run(ai);
      expect(failure, isNull);
      expect(menu.map((m) => m.slot), weekSlots);
      expect(ai.features, ['week-menu', 'week-menu']);
      expect(ai.requests, hasLength(2));
      expect(ai.requests.first.first.content, contains('Тыква 1 шт'));
      expect(ai.requests.first.last.content, contains('Итальянская'));
      expect(ai.requests.last.last.content, contains('нут'));
      expect(ai.requests.last.last.content, isNot(contains('4 dinner')));
    });

    test('asks again for missing meals', () async {
      final first = days(1, 4).split('\n')..removeLast();
      final ai = FakeAi([
        first.join('\n'),
        '${line(weekSlots[11])}\n${days(5, 7)}',
      ]);
      final (failure, menu) = await run(ai);
      expect(failure, isNull);
      expect(menu, hasLength(21));
    });

    test('keeps the ready part after an error and continues it', () async {
      final (failure, part) = await run(FakeAi([days(1, 4), null]));
      expect(failure, isA<NetworkFailure>());
      expect(part, hasLength(12));

      final ai = FakeAi([days(5, 7)]);
      final (next, menu) = await run(ai, meals: part);
      expect(next, isNull);
      expect(menu, hasLength(21));
      expect(ai.requests, hasLength(1));
    });

    test('stops when the model does not follow the format', () async {
      final ai = FakeAi(['Не могу помочь']);
      final (failure, menu) = await run(ai);
      expect(failure, isNotNull);
      expect(menu, isEmpty);
      expect(ai.requests, hasLength(4));
    });

    test('dishes with allergens are dropped', () async {
      final ai = FakeAi([
        days(1, 7, food: 'Арахис жареный=20 g'),
        days(1, 4),
        days(5, 7),
      ]);
      final (failure, menu) = await run(
        ai,
        context: const AiContext(
          briefProducts: [
            BriefProductEntity(title: 'арахис', leading: kAllergenMarker),
          ],
        ),
      );
      expect(failure, isNull);
      expect(menu.expand((m) => m.ingredients).map((i) => i.name).toSet(), {
        'рис',
      });
    });
  });
}
