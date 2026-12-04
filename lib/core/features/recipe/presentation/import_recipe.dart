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
  final ok = switch (choice.kind) {
    RecipeTargetKind.createShared =>
      await RecipeCreator.createShared(recipe) != null,
    RecipeTargetKind.createPersonal =>
      await RecipeCreator.createPersonal(recipe) != null,
    RecipeTargetKind.existing => (await RecipeCreator.addToExisting(
      recipe,
      choice.existingLid!,
    )).isEmpty,
  };
  if (context.mounted) {
    PoraSnackbar.show(
      context,
      message: ok ? context.l10n.done : context.l10n.commonError,
    );
  }
  return ok;
}
