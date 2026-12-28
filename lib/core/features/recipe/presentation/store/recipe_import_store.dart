import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/domain/recipe_creator.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe_ingredient.dart';
import 'package:pora/core/features/recipe/domain/usecase/parse_recipe_from_url.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/features/recipe/domain/recipe_import_failure.dart';
part 'recipe_import_store.g.dart';

class RecipeImportStore = _RecipeImportStoreBase with _$RecipeImportStore;

/// Строка UI: ингредиент + возможный найденный дубль.
class RecipeRow {
  final RecipeIngredient ingredient;

  RecipeRow({required this.ingredient});
}

abstract class _RecipeImportStoreBase with Store {
  _RecipeImportStoreBase({required this.lid}) : fid = null;

  final String lid;
  final String? fid;

  @observable
  String url = '';

  @observable
  RecipeEntity? recipe;

  @observable
  bool isLoading = false;

  @observable
  Failure? failure;

  @observable
  ObservableList<RecipeRow> rows = ObservableList<RecipeRow>();

  @observable
  ObservableSet<int> selected = ObservableSet<int>();

  @computed
  int get selectedCount => selected.length;

  @action
  void setUrl(String value) => url = value;

  @action
  void toggle(int index) {
    if (selected.contains(index)) {
      selected.remove(index);
    } else {
      selected.add(index);
    }
  }

  @action
  Future<void> parse({String languageCode = 'ru'}) async {
    isLoading = true;
    failure = null;
    final watch = Stopwatch()..start();
    final result = await GetIt.I<ParseRecipeFromUrlUseCase>().call(
      url: url,
      languageCode: languageCode,
    );
    isLoading = false;
    final host = Uri.tryParse(url.trim())?.host ?? '';
    if (result.isLeft) {
      recipe = null;
      rows = ObservableList<RecipeRow>();
      selected = ObservableSet<int>();
      failure = result.left;
      AnalyticsService.instance.logRecipeImportFailed(
        reason: _failureReason(result.left),
        host: host,
        durationMs: watch.elapsedMilliseconds,
      );
      return;
    }

    recipe = result.right;
    AnalyticsService.instance.logRecipeImport(
      source: host.contains('youtu') ? 'youtube' : 'web',
      extractor: result.right.extractor,
      host: host,
      ingredients: result.right.ingredients.length,
      durationMs: watch.elapsedMilliseconds,
    );
    rows = ObservableList<RecipeRow>.of(
      result.right.ingredients.map(
        (ingredient) => RecipeRow(ingredient: ingredient),
      ),
    );
    selected = ObservableSet<int>.of(List<int>.generate(rows.length, (i) => i));
  }

  @action
  Future<RecipeAddResult> addSelected() async {
    final picked = [
      for (var i = 0; i < rows.length; i++)
        if (selected.contains(i)) rows[i].ingredient,
    ];
    return RecipeCreator.addIngredients(picked, lid);
  }

  static String _failureReason(Failure failure) {
    if (failure is RecipeImportFailure) return failure.kind.name;
    if (failure.isConnectivity) return 'network';
    return failure.runtimeType.toString();
  }

  @action
  void reset() {
    recipe = null;
    rows = ObservableList<RecipeRow>();
    selected = ObservableSet<int>();
    failure = null;
    url = '';
  }
}
