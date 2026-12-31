import 'package:pora/core/features/recipe/presentation/recipe_failure_text.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/features/recipe/domain/recipe_creator.dart';
import 'package:pora/core/features/recipe/presentation/widgets/recipe_target_sheet.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Спрашивает, в какой список добавить продукты, и добавляет их.
/// `true` — добавлены.
Future<bool> importRecipe(BuildContext context, RecipeEntity recipe) async {
  if (!await ConnectivityGuard.checkWrite(context)) return false;
  if (!context.mounted) return false;
  final choice = await showRecipeTargetSheet(context);
  if (choice == null || !context.mounted) return false;
  if (choice.kind != RecipeTargetKind.existing &&
      (!await ensureCanCreateList(context) || !context.mounted)) {
    return false;
  }
  final result = await switch (choice.kind) {
    RecipeTargetKind.createShared => RecipeCreator.createShared(recipe),
    RecipeTargetKind.createPersonal => RecipeCreator.createPersonal(recipe),
    RecipeTargetKind.existing => RecipeCreator.addToExisting(
      recipe,
      choice.existingLid!,
    ),
  };
  if (context.mounted) showRecipeAddResult(context, result);
  return result.failure == null;
}

/// Чем закончилось добавление продуктов рецепта в список.
void showRecipeAddResult(BuildContext context, RecipeAddResult result) {
  final l = context.l10n;
  final failure = result.failure;
  if (failure == null) {
    PoraSnackbar.show(context, message: l.done, type: PoraSnackType.success);
    return;
  }
  PoraSnackbar.failureText(
    context,
    result.added > 0
        ? FailureText(l.errorRecipePartly, l.errorRecipePartlyHint)
        : recipeFailureText(l, failure, title: l.quickAddFailed),
  );
}
