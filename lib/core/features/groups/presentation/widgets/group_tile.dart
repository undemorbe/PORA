import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

/// Плитка списка: картинки того, что осталось купить, название и счётчик.
class GroupTile extends StatelessWidget {
  const GroupTile({
    super.key,
    required this.group,
    required this.onOpen,
    this.onInvite,
    this.onLeave,
    this.onDelete,
  });

  final GroupEntity group;
  final VoidCallback onOpen;
  final VoidCallback? onInvite;
  final VoidCallback? onLeave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final items = group.list.sections.expand((s) => s.items).toList();
    final toBuy = items.where((p) => !p.checked).toList();
    final status = items.isEmpty
        ? l.listEmpty
        : toBuy.isEmpty
        ? l.allBought
        : l.itemsLeft(toBuy.length);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Semantics(
            button: true,
            label: '${group.list.name}, $status',
            excludeSemantics: true,
            onTap: onOpen,
            child: ProductKinds(
              names: [for (final p in toBuy.take(4)) p.name],
              builder: (context, kinds) => PressBounce(
                child: Material(
                  color: kinds.isEmpty
                      ? c.surface
                      : productTint(context, kinds.first),
                  borderRadius: PoraRadii.tile,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onOpen,
                    child: Padding(
                      padding: const EdgeInsets.all(PoraSpacing.md),
                      child: _Mosaic(kinds),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // Без семантики TapFeedback эту область не видит.
                onTap: () {
                  AppFeedback.instance.tap();
                  onOpen();
                },
                excludeFromSemantics: true,
                child: ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (group.isPersonal) ...[
                              Icon(
                                PhosphorIconsBold.user,
                                size: 16,
                                color: c.textMuted,
                              ),
                              const SizedBox(width: 4),
                            ],
                            Flexible(
                              child: Text(
                                group.list.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PoraText.button,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PoraText.body.copyWith(color: c.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (onInvite != null || onLeave != null || onDelete != null)
              PopupMenuButton<VoidCallback>(
                tooltip: '${l.more}: ${group.list.name}',
                onSelected: (action) => action(),
                icon: const Icon(PhosphorIconsBold.dotsThree, size: 24),
                itemBuilder: (_) => [
                  if (onInvite != null)
                    PopupMenuItem(
                      value: onInvite,
                      child: Text(l.settingsInvitePill),
                    ),
                  if (onLeave != null)
                    PopupMenuItem(value: onLeave, child: Text(l.leaveList)),
                  if (onDelete != null)
                    PopupMenuItem(
                      value: onDelete,
                      child: Text(
                        l.deleteList,
                        style: TextStyle(color: c.danger),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Mosaic extends StatelessWidget {
  const _Mosaic(this.kinds);

  final List<ProductKind> kinds;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, box) {
        if (kinds.length < 2) {
          return Center(
            child: ProductArt(
              kinds.firstOrNull ?? ProductCatalog.fallback,
              size: box.maxWidth * 0.6,
              muted: kinds.isEmpty,
            ),
          );
        }
        final size = box.maxWidth / 2;
        return Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final kind in kinds)
                SizedBox.square(
                  dimension: size,
                  child: Center(child: ProductArt(kind, size: size * 0.78)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Последняя плитка сетки — создать список.
class NewListTile extends StatelessWidget {
  const NewListTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Semantics(
            button: true,
            label: context.l10n.newList,
            excludeSemantics: true,
            onTap: onTap,
            child: PressBounce(
              child: Material(
                color: c.surface,
                borderRadius: PoraRadii.tile,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Icon(
                    PhosphorIconsBold.plus,
                    size: 44,
                    color: c.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        ExcludeSemantics(
          child: Text(context.l10n.newList, style: PoraText.button),
        ),
      ],
    );
  }
}
