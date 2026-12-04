import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_picker_sheet.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

enum RecipeTargetKind { createPersonal, createShared, existing }

class RecipeTargetChoice {
  const RecipeTargetChoice({required this.kind, this.existingLid});
  final RecipeTargetKind kind;
  final String? existingLid;
}

/// Куда добавить рецепт: новый список или один из существующих.
Future<RecipeTargetChoice?> showRecipeTargetSheet(BuildContext context) {
  return showModalBottomSheet<RecipeTargetChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) {
      final l = context.l10n;
      void pop(RecipeTargetKind kind, [String? lid]) =>
          Navigator.of(context)
              .pop(RecipeTargetChoice(kind: kind, existingLid: lid));
      return ListPickerBody(
        onPick: (lid) => pop(RecipeTargetKind.existing, lid),
        before: [
          ListTile(
            title: Text(l.newList, style: PoraText.bodyLarge),
            onTap: () => pop(RecipeTargetKind.createPersonal),
          ),
          ListTile(
            title: Text(l.newList, style: PoraText.bodyLarge),
            subtitle: Text(l.sharedListHint),
            onTap: () => pop(RecipeTargetKind.createShared),
          ),
          const Divider(),
        ],
      );
    },
  );
}
