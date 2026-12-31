import 'package:pora/core/features/recipe/domain/recipe_import_failure.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/lists/domain/create_shared_list.dart';
import 'package:pora/core/features/lists/domain/usecase/create_list.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe_ingredient.dart';
import 'package:pora/core/features/recipe/domain/recipe_units.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';

/// Итог добавления: сколько продуктов попало в список и первая ошибка.
typedef RecipeAddResult = ({int added, Failure? failure});

/// Универсальный executor рецепт-таргетинга. Один код для recipe_import_screen
/// и для chat message (когда AI вернул `<recipe>` тег).
class RecipeCreator {
  const RecipeCreator._();

  /// Создаёт общую группу с именем рецепта, добавляет все ингредиенты.
  static Future<RecipeAddResult> createShared(RecipeEntity recipe) =>
      _createAndFill(recipe, createSharedList);

  /// Создаёт личный список + заливает ингредиенты.
  static Future<RecipeAddResult> createPersonal(RecipeEntity recipe) =>
      _createAndFill(
        recipe,
        (name) => GetIt.I<CreateListUseCase>().call(name: name),
      );

  /// Заливает ингредиенты в существующий список.
  static Future<RecipeAddResult> addToExisting(
    RecipeEntity recipe,
    String lid,
  ) => addIngredients(recipe.ingredients, lid);

  static Future<RecipeAddResult> _createAndFill(
    RecipeEntity recipe,
    Future<Either<Failure, String>> Function(String name) create,
  ) async {
    if (recipe.ingredients.isEmpty) return _noIngredients;
    final res = await create(recipe.title);
    if (res.isLeft) return (added: 0, failure: res.left);
    // create-list сразу отдаёт id; GroupsStore обновится по WS-событию семьи.
    return addIngredients(recipe.ingredients, res.right);
  }

  static const RecipeAddResult _noIngredients = (
    added: 0,
    failure: RecipeImportFailure(
      'Recipe has no ingredients',
      kind: RecipeScrapeErrorKind.noIngredients,
    ),
  );

  /// Добавляет ингредиенты в список [lid]: количество и единица переводятся
  /// в единицы списка покупок ([RecipeUnits.toShopping]) — «0.5 кг» станет
  /// «500 г», «2 ст. л.» — «1 шт».
  static Future<RecipeAddResult> addIngredients(
    Iterable<RecipeIngredient> ingredients,
    String lid,
  ) async {
    var added = 0;
    Failure? failure;
    final addUC = GetIt.I<AddItemUseCase>();
    for (final ing in ingredients) {
      final shopping = RecipeUnits.toShopping(ing.quantity, ing.unit);
      final res = await addUC.call(
        listId: lid,
        name: ing.name,
        section: AddItemDefaults.defaultSection,
        quantity: shopping.quantity,
        unit: shopping.unit,
        priority: 0,
        urgent: false,
        remindEveryDays: null,
      );
      if (res.isLeft) {
        failure ??= res.left;
      } else {
        added++;
      }
    }
    if (ingredients.isNotEmpty) {
      AnalyticsService.instance.logRecipeItemsAdded(
        count: ingredients.length,
        failed: ingredients.length - added,
      );
    }
    return (added: added, failure: failure);
  }
}
