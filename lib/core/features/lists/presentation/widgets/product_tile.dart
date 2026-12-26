import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/presentation/item_labels.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

/// «2 л», «10 шт»; для одной штуки подпись не нужна.
String? amountLabel(BuildContext context, ProductEntity p) {
  final single = p.quantity <= 1 && p.unit == AddItemDefaults.defaultUnit;
  return single ? null : context.l10n.quantityWithUnit(p.quantity, p.unit);
}

/// Плитка товара. Тап — купил / вернул, «…» или долгий тап — карточка.
class ProductTile extends StatelessWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onToggle,
    required this.onEdit,
  });

  final ProductEntity product;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  static const _radius = BorderRadius.all(Radius.circular(16));

  @override
  Widget build(BuildContext context) => ProductKinds(
    names: [product.name],
    builder: (context, kinds) => _tile(context, kinds.single),
  );

  Widget _tile(BuildContext context, ProductKind kind) {
    final c = context.colors;
    final l = context.l10n;
    final done = product.checked;
    final urgent = product.urgent && !done;
    final ink = done ? c.textSubtle : productTileInk;
    final amount = amountLabel(context, product);

    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            checked: done,
            label: [product.name, ?amount, if (urgent) l.listUrgent].join(', '),
            excludeSemantics: true,
            onTap: onToggle,
            onLongPress: onEdit,
            child: PressBounce(
              child: Material(
                color: done ? c.surface : productTint(context, kind),
                shape: RoundedRectangleBorder(
                  borderRadius: _radius,
                  side: urgent
                      ? BorderSide(color: context.colors.primary, width: 4)
                      : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onToggle,
                  onLongPress: onEdit,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: ProductArt(kind, size: 60, muted: done),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: PoraText.itemTitle.copyWith(
                            color: ink,
                            fontSize: 14,
                            height: 1.15,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        if (amount != null)
                          Text(
                            amount,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PoraText.small.copyWith(color: ink),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 0,
          top: 0,
          child: IconButton(
            onPressed: onEdit,
            tooltip: l.editItem(product.name),
            icon: Icon(PhosphorIconsBold.dotsThree, size: 20, color: ink),
          ),
        ),
      ],
    );
  }
}
