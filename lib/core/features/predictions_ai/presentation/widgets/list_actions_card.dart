import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/add_item/presentation/item_labels.dart';
import 'package:pora/core/features/predictions_ai/domain/lists/list_action.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';

/// Изменения списков, которые предложил AI. Без нажатия ничего не меняется.
class ListActionsCard extends StatelessWidget {
  const ListActionsCard({
    super.key,
    required this.actions,
    required this.busy,
    required this.onApply,
  });

  /// Пусто — всё уже применено.
  final List<ListAction> actions;
  final bool busy;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: PoraSpacing.xs),
      child: PoraCard(
        padding: const EdgeInsets.all(PoraSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: actions.isEmpty
              ? [Text(l.done, style: PoraText.body)]
              : [
                  ..._rows(context, l),
                  const SizedBox(height: PoraSpacing.sm),
                  PoraPrimaryButton(
                    label: l.listActionsApply,
                    isLoading: busy,
                    onPressed: onApply,
                  ),
                ],
        ),
      ),
    );
  }

  List<Widget> _rows(BuildContext context, AppLocalizations l) {
    final rows = <Widget>[];
    void add(String text, {TextStyle? style}) => rows.add(
      Padding(
        padding: const EdgeInsets.only(bottom: PoraSpacing.xs),
        child: Text(text, style: style ?? PoraText.body),
      ),
    );
    String product(NewProduct p) =>
        '+ ${p.name}, ${l.quantityWithUnit(p.quantity, p.unit)}';

    String? list;
    for (final action in actions) {
      // Название списка — один раз над его изменениями.
      if (action is CreateListAction) {
        add(l.listActionsCreate(action.listName), style: PoraText.bodyLarge);
        list = null;
      } else if (action.listName != list) {
        add(action.listName, style: PoraText.bodyLarge);
        list = action.listName;
      }
      switch (action) {
        case CreateListAction(:final products):
          products.map(product).forEach(add);
        case AddProductAction():
          add(product(action.product));
        case UpdateProductAction(:final item, :final changed):
          final before = l.quantityWithUnit(item.quantity, item.unit);
          final after = l.quantityWithUnit(changed.quantity, changed.unit);
          add(
            '${item.name}: '
            '${[if (changed.name != item.name) changed.name, if (after != before) '$before → $after'].join(', ')}',
          );
        case MarkBoughtAction(:final item, :final bought):
          add(
            bought
                ? l.listActionsBought(item.name)
                : l.listActionsNotBought(item.name),
          );
        case DeleteProductAction(:final item):
          add(
            l.listActionsDelete(item.name),
            style: PoraText.body.copyWith(color: context.colors.danger),
          );
      }
    }
    return rows;
  }
}
