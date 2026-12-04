import 'dart:async';

import 'package:mobx/mobx.dart';
import 'package:pora/core/features/brief/domain/usecases/get_brief.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/user_lists.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe_ingredient.dart';
import 'package:pora/core/features/week_menu/domain/generate_week_menu.dart';
import 'package:pora/core/features/week_menu/domain/week_menu.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/cache/hive_json_cache.dart';
import 'package:pora/core/internal/errors/failure.dart';

part 'week_menu_store.g.dart';

const maxMenuServings = 12;

class WeekMenuStore = _WeekMenuStoreBase with _$WeekMenuStore;

abstract class _WeekMenuStoreBase with Store {
  _WeekMenuStoreBase({
    required this.generateMenu,
    required this.loadLists,
    required this.getBrief,
  });

  final GenerateWeekMenuUseCase generateMenu;
  final LoadUserListsUseCase loadLists;
  final GetBriefUseCase getBrief;

  /// Меню нужно всю неделю, поэтому хранится на устройстве до выхода.
  static const _cacheKey = 'week-menu';

  @observable
  ObservableList<MenuMeal> meals = ObservableList();

  @observable
  int servings = 2;

  /// Всё, что есть в списках пользователя.
  @observable
  List<ProductEntity> products = const [];

  /// Строки покупок, которые пользователь отметил или снял сам.
  @observable
  ObservableSet<String> toggled = ObservableSet();

  @observable
  bool isLoading = false;

  @observable
  Failure? failure;

  @computed
  bool get isComplete => meals.length == weekSlots.length;

  @computed
  List<MenuPurchase> get purchases =>
      menuPurchases(meals: meals, servings: servings, products: products);

  /// По умолчанию выбрано то, чего ещё нет.
  bool isSelected(MenuPurchase p) => p.available == toggled.contains(p.key);

  @computed
  List<RecipeIngredient> get selected => [
    for (final p in purchases.where(isSelected))
      RecipeIngredient(
        name: p.name,
        raw: p.name,
        quantity: '${p.quantity}',
        unit: p.unit,
      ),
  ];

  @action
  void toggle(MenuPurchase p) {
    if (!toggled.remove(p.key)) toggled.add(p.key);
  }

  @action
  void setServings(int value) {
    servings = value.clamp(1, maxMenuServings);
    if (meals.isNotEmpty) _save();
  }

  @action
  Future<void> load() async {
    unawaited(refreshProducts());
    final saved = await HiveJsonCache.read(_cacheKey);
    if (saved is! Map || meals.isNotEmpty || isLoading) return;
    final lines = saved['meals'];
    final count = saved['servings'];
    if (count is int) servings = count.clamp(1, maxMenuServings);
    if (lines is List) {
      meals = ObservableList.of(
        lines.map((line) => MenuMeal.parse('$line')).nonNulls,
      );
    }
  }

  @action
  Future<void> refreshProducts() async {
    final lists = await loadLists();
    if (lists == null) return;
    products = lists.products.toList();
    toggled.clear();
  }

  /// [resume] — дополнить меню, которое не удалось составить до конца.
  @action
  Future<void> generate({
    required String languageCode,
    String cuisine = '',
    String wishes = '',
    bool resume = false,
  }) async {
    if (isLoading) return;
    isLoading = true;
    failure = null;
    final watch = Stopwatch()..start();
    try {
      final brief = getBrief();
      await refreshProducts();
      failure = await generateMenu(
        languageCode: languageCode,
        cuisine: cuisine,
        wishes: wishes,
        products: products,
        context: AiContext(briefProducts: (await brief)?.products ?? const []),
        meals: resume ? meals.toList() : const [],
        onProgress: _show,
      );
      AnalyticsService.instance.logAiResponse(
        kind: 'week_menu',
        success: failure == null,
        latencyMs: watch.elapsedMilliseconds,
        error: failure?.runtimeType.toString(),
      );
    } finally {
      isLoading = false;
    }
  }

  @action
  void _show(List<MenuMeal> ready) {
    if (ready.isEmpty) return;
    meals = ObservableList.of(ready);
    _save();
  }

  void _save() => unawaited(
    HiveJsonCache.put(_cacheKey, {
      'servings': servings,
      'meals': [for (final meal in meals) meal.toLine()],
    }),
  );
}
