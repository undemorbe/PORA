import 'package:pora/core/features/predictions_ai/presentation/ai_feedback.dart';
import 'package:pora/core/features/recipe/domain/recipe_import_failure.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';

/// Почему рецепт не импортировался и что с этим делать.
///
/// [online] отличает сайт, который не открылся, от пропавшего интернета:
/// для сетевого клиента это одна и та же ошибка.
FailureText recipeFailureText(
  AppLocalizations l,
  Failure failure, {
  bool online = false,
  String? title,
}) {
  final page = FailureText(
    l.errorRecipePage,
    l.errorRecipePageHint,
    FailureRemedy.retry,
  );
  return switch (failure) {
    RecipeImportFailure(:final kind, :final cause) => switch (kind) {
      RecipeScrapeErrorKind.invalidUrl => FailureText(
        l.errorRecipeLink,
        l.errorRecipeLinkHint,
      ),
      RecipeScrapeErrorKind.http => page,
      RecipeScrapeErrorKind.noIngredients => FailureText(
        l.errorRecipeEmpty,
        l.errorRecipeEmptyHint,
      ),
      RecipeScrapeErrorKind.youtube => FailureText(
        l.errorRecipeVideo,
        l.errorRecipeVideoHint,
      ),
      RecipeScrapeErrorKind.ai => aiFailureText(l, cause ?? failure),
    },
    NetworkFailure() when online => page,
    _ => FailureText.of(l, failure, title: title),
  };
}
