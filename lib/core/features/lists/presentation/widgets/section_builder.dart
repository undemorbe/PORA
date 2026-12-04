import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/lists/domain/entity/lists/lists.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/item_detail/presentation/store/item_details_store.dart';
import 'package:pora/core/features/item_detail/presentation/widgets/notify_sheet.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_empty_state.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_item_tile.dart';
import 'package:pora/core/features/lists/presentation/widgets/delete_list_dialog.dart';
import 'package:pora/core/features/lists/presentation/widgets/section_group.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';

const int _kPreviewProductsLimit = 3;

class SectionBuilder extends StatelessWidget {
  const SectionBuilder({
    super.key,
    required this.listStore,
    required this.isPreview,
    this.members,
    this.lid,
    this.onListClosed,
  });

  final ListStore listStore;
  final bool isPreview;
  final String? lid;
  final List<MemberEntity>? members;

  /// Превью: вызывается после возврата из открытого списка — товары в нём
  /// могли поменяться, а WS превью слушает только события уровня списка.
  final Future<void> Function()? onListClosed;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final Widget child;
        if (listStore.errorMessage != null) {
          child = Center(
            key: const ValueKey('error'),
            child: Padding(
              padding: const EdgeInsets.all(PoraSpacing.lg),
              child: Text(
                listStore.errorMessage ?? context.l10n.tryToUpdate,
                style: PoraText.body,
                textAlign: TextAlign.center,
              ),
            ),
          );
        } else {
          child = KeyedSubtree(
            key: const ValueKey('content'),
            child: isPreview ? _buildPreview(context) : _buildConcrete(context),
          );
        }
        return child;
      },
    );
  }

  Widget _buildPreview(BuildContext context) {
    final preview = listStore.listsWithPreview;
    if (preview == null) {
      // Первая загрузка ещё идёт — не пугаем «Попробуйте обновить».
      return listStore.isLoading
          ? const _Loading()
          : Center(child: Text(context.l10n.tryToUpdate));
    }
    final lists = preview.lists;
    if (lists.isEmpty) {
      return ListEmptyState(
        title: context.l10n.listsEmptyTitle,
        subtitle: context.l10n.listsEmptySubtitle,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final list in lists)
          Padding(
            padding: const EdgeInsets.only(bottom: PoraSpacing.lg),
            child: _PreviewListCard(
              list: list,
              members: members ?? const [],
              onClosed: onListClosed,
              onDelete: () async {
                final ok = await confirmDeleteList(
                  context,
                  listName: list.name,
                );
                if (ok) await listStore.deleteList(lid: list.id);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildConcrete(BuildContext context) {
    final hasList = listStore.list != null;
    if (!hasList) {
      // Без списка после загрузки — реальный сбой (ни сервера, ни кэша).
      return listStore.isLoading
          ? const _Loading()
          : Center(child: Text(context.l10n.tryToUpdate));
    }
    final sections = listStore.filteredSections;
    if (sections.isEmpty) {
      if (listStore.query.trim().isEmpty) {
        // Список загружен, просто в нём ещё ничего нет.
        return ListEmptyState(
          title: context.l10n.listNoProductsTitle,
          subtitle: context.l10n.listNoProductsSubtitle,
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: PoraSpacing.xl),
        child: Center(
          child: Text(
            context.l10n.searchNothingFound,
            style: PoraText.subtitle,
          ),
        ),
      );
    }

    Future<void> onProductTap(ProductEntity p) async {
      var deleted = false;
      await context.router.push(
        ItemDetailRoute(
          itemId: p.id,
          additionalEffectOnDeletion: () {
            deleted = true;
            listStore.getConcreteList(lid: lid ?? '');
          },
        ),
      );
      // Правки в карточке офлайн не приходят WS-эхом — после возврата
      // перечитываем список (офлайн отдаст пропатченный кэш, онлайн —
      // свежие данные). Удаление уже перегрузило список само.
      final listId = lid;
      if (deleted || listId == null || !context.mounted) return;
      await listStore.getConcreteList(lid: listId);
    }

    Future<void> onNotify(ProductEntity p) async {
      // Одноразовый store — только для notify() action.
      final s = ItemDetailsStore(itemId: p.id);
      await showNotifySheet(
        context,
        store: s,
        itemName: p.name,
        candidates: listStore.derivedMembers,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final section in sections)
          SectionGroup(
            section: section,
            onProductTap: onProductTap,
            onDeleteConfirmed: (p) => listStore.deleteItem(itemId: p.id),
            onNotify: onNotify,
            onToggleBought: (p) => listStore.toggleItemBought(itemId: p.id),
          ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: PoraSpacing.xl),
      child: Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}

class _PreviewListCard extends StatelessWidget {
  const _PreviewListCard({
    required this.list,
    required this.members,
    required this.onDelete,
    this.onClosed,
  });

  final ListEntity list;
  final List<MemberEntity> members;
  final Future<void> Function() onDelete;
  final Future<void> Function()? onClosed;

  @override
  Widget build(BuildContext context) {
    final allItems = <ProductEntity>[for (final s in list.sections) ...s.items];
    final visible = allItems.take(_kPreviewProductsLimit).toList();
    final hidden = allItems.length - visible.length;

    Future<void> openList() async {
      await context.router.push(
        ListRoute(listId: list.id, listName: list.name, members: members),
      );
      // В списке могли добавить/купить товары — освежаем превью.
      await onClosed?.call();
    }

    final card = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: openList,
      child: PoraCard(
        padding: const EdgeInsets.symmetric(vertical: PoraSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                PoraSpacing.lg,
                PoraSpacing.md,
                PoraSpacing.lg,
                PoraSpacing.xs,
              ),
              child: Text(list.name, style: PoraText.heading),
            ),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PoraSpacing.lg,
                  vertical: PoraSpacing.md,
                ),
                child: Text(
                  context.l10n.familiesNoUrgent,
                  style: PoraText.subtitle,
                ),
              )
            else
              for (var i = 0; i < visible.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: PoraSpacing.lg,
                    endIndent: PoraSpacing.lg,
                    color: Theme.of(context).dividerColor,
                  ),
                ListItemTile(
                  item: visible[i],
                  addedBy: visible[i].addedBy,
                  isCompact: true,
                  onTap: openList,
                ),
              ],
            if (hidden > 0)
              _ShowAllButton(
                label: '${context.l10n.showAll} ($hidden)',
                onTap: openList,
              ),
          ],
        ),
      ),
    );

    return ClipRRect(
      borderRadius: PoraRadii.card,
      child: Slidable(
        key: ValueKey('preview_${list.id}'),
        startActionPane: ActionPane(
          motion: const BehindMotion(),
          extentRatio: 0.28,
          children: [
            SlidableAction(
              onPressed: (_) => onDelete(),
              backgroundColor: PoraColors.danger,
              foregroundColor: PoraColors.inkInverse,
              icon: PhosphorIconsFill.trash,
              label: context.l10n.delete,
            ),
          ],
        ),
        child: card,
      ),
    );
  }
}

class _ShowAllButton extends StatelessWidget {
  const _ShowAllButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: PoraRadii.card,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PoraSpacing.lg,
          vertical: PoraSpacing.md,
        ),
        child: Row(
          children: [
            Text(
              label,
              style: PoraText.button.copyWith(color: PoraColors.primary),
            ),
            const Spacer(),
            const PhosphorIcon(
              PhosphorIconsRegular.caretRight,
              size: 18,
              color: PoraColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
