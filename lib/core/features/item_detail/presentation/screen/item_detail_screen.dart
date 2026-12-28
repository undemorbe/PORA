import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/add_item/presentation/item_labels.dart';
import 'package:pora/core/features/add_item/presentation/widgets/quantity_stepper.dart';
import 'package:pora/core/features/add_item/presentation/widgets/section_selector.dart';
import 'package:pora/core/features/add_item/presentation/widgets/unit_selector.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/features/item_detail/domain/item_draft.dart';
import 'package:pora/core/features/item_detail/presentation/store/item_details_store.dart';
import 'package:pora/core/features/item_detail/presentation/widgets/delete_confirmation_dialog.dart';
import 'package:pora/core/features/item_detail/presentation/widgets/notify_sheet.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/offline/outbox_replayer.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';

/// Карточка товара: всё правится на месте, сохраняется одной кнопкой.
@RoutePage()
class ItemDetailPage extends StatefulWidget {
  const ItemDetailPage({super.key, required this.itemId, this.listId});

  final String itemId;

  /// Список, из которого открыли товар: по нему находим семью.
  final String? listId;

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  late final ItemDetailsStore store;
  StreamSubscription<FlushOutcome>? _syncSub;
  ItemDraft? _draft;

  @override
  void initState() {
    super.initState();
    store = ItemDetailsStore(itemId: widget.itemId);
    _load();
    // Очередь доехала до сервера (или отклонена) — перечитываем товар.
    _syncSub = GetIt.I<OutboxReplayer>().events.listen((_) {
      // Несохранённую правку не затираем.
      if (mounted && !store.isDeleted && _draft?.isChanged != true) _load();
    });
  }

  @override
  void dispose() {
    _syncSub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    await store.load();
    final item = store.item;
    if (mounted && item != null) setState(() => _draft = ItemDraft(item));
  }

  Future<void> _save(ItemDraft d) async {
    final ok = await store.save(
      quantity: d.quantity,
      unit: d.unit,
      section: d.section,
      urgent: d.urgent,
      remindEveryDays: d.remindDays,
      clearRemind: d.remindDays == null,
    );
    if (!mounted) return;
    if (!ok) return _showFailure();
    _snackIfQueued();
    await context.router.maybePop();
  }

  Future<void> _toggleBought() async {
    final bought = store.item?.checked ?? false;
    AppFeedback.instance.play(bought ? FeedbackCue.uncheck : FeedbackCue.check);
    final ok = await store.toggleBought();
    if (!mounted) return;
    if (!ok) return _showFailure();
    _snackIfQueued();
    await context.router.maybePop();
  }

  void _showFailure([String? title]) => PoraSnackbar.failure(
    context,
    store.failure ?? const UnexpectedFailure('item change failed'),
    title: title ?? context.l10n.changeFailed,
  );

  void _snackIfQueued() {
    if (!mounted || !store.lastWriteQueued) return;
    PoraSnackbar.show(context, message: context.l10n.offlineSavedQueued);
  }

  /// Семья списка; у личного списка — `null`.
  GroupEntity? get _family => GetIt.I<GroupsStore>().groups
      .where((g) => g.list.id == widget.listId && g.familyId != null)
      .firstOrNull;

  List<MemberEntity> get _otherMembers {
    final me = GetIt.I<GroupsStore>().currentUserId;
    return [...?_family?.members.where((m) => m.id != me)];
  }

  Future<void> _notify() async {
    final it = store.item;
    if (it == null) return;
    final others = _otherMembers;
    if (others.isEmpty) {
      PoraSnackbar.show(context, message: context.l10n.nooneToNotify);
      return;
    }
    final sent = await showNotifySheet(
      context,
      store: store,
      itemName: it.name,
      candidates: others,
    );
    if (!mounted || sent == null) return;
    if (!sent) return _showFailure(context.l10n.errorNotify);
    PoraSnackbar.show(
      context,
      message: store.lastWriteQueued
          ? context.l10n.offlineSavedQueued
          : context.l10n.notifySent,
      type: store.lastWriteQueued ? PoraSnackType.info : PoraSnackType.success,
    );
  }

  Future<void> _delete() async {
    final ok = await confirmDeleteItem(context);
    if (!ok || !mounted) return;
    final res = await store.delete();
    if (!mounted) return;
    if (!res) return _showFailure();
    AppFeedback.instance.play(FeedbackCue.remove);
    _snackIfQueued();
    await context.router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Observer(
          builder: (context) {
            final draft = _draft;
            final saving = store.isLoading && draft != null;
            if (draft == null) {
              return Padding(
                padding: const EdgeInsets.all(PoraSpacing.lg),
                child: Column(
                  children: [
                    const ScreenBackHeader(title: ''),
                    if (store.isLoading || store.item != null)
                      const Expanded(child: PoraLoader())
                    else if (store.failure case final failure?)
                      PoraFailureMessage(
                        failure,
                        title: l.errorDuringLoading,
                        onRetry: _load,
                      ),
                  ],
                ),
              );
            }
            return Column(
              children: [
                Expanded(child: _fields(context, draft)),
                Padding(
                  padding: const EdgeInsets.all(PoraSpacing.lg),
                  child: draft.isChanged
                      ? PoraPrimaryButton(
                          label: l.save,
                          isLoading: saving,
                          onPressed: () => _save(draft),
                        )
                      : PoraOutlineButton(
                          label: draft.source.checked
                              ? l.returnToList
                              : l.itemDetailMarkBought,
                          onPressed: _toggleBought,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _fields(BuildContext context, ItemDraft d) {
    final l = context.l10n;
    final c = context.colors;
    final item = d.source;
    final author = item.addedBy?.name ?? '';
    const gap = SizedBox(height: PoraSpacing.xxl);

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: PoraSpacing.lg,
        vertical: PoraSpacing.sm,
      ),
      children: [
        const ScreenBackHeader(title: ''),
        const SizedBox(height: PoraSpacing.sm),
        Row(
          children: [
            ProductKinds(
              names: [item.name],
              builder: (context, kinds) => Container(
                width: 92,
                height: 92,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: productTint(context, kinds.single),
                  borderRadius: PoraRadii.card,
                ),
                child: ProductArt(kinds.single, size: 60),
              ),
            ),
            const SizedBox(width: PoraSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: PoraText.title),
                  if (author.isNotEmpty)
                    Text(
                      l.addedByName(author),
                      style: PoraText.body.copyWith(color: c.textMuted),
                    ),
                ],
              ),
            ),
          ],
        ),
        gap,
        Center(
          child: QuantityStepper(
            label: l.quantityWithUnit(d.quantity, d.unit),
            onDecrement: d.canDecrement ? () => setState(d.decrement) : null,
            onIncrement: () => setState(d.increment),
          ),
        ),
        const SizedBox(height: PoraSpacing.lg),
        Center(
          child: UnitSelector(
            value: d.unit,
            isCustom: !AddItemDefaults.units.contains(d.unit),
            onChanged: (v) => setState(() => d.unit = v),
          ),
        ),
        gap,
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.urgent, style: PoraText.bodyLarge),
          value: d.urgent,
          onChanged: (v) => setState(() => d.urgent = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.itemRemind, style: PoraText.bodyLarge),
          value: d.remindDays != null,
          onChanged: (v) => setState(() => d.toggleRemind(v)),
        ),
        if (d.remindDays case final days?)
          Padding(
            padding: const EdgeInsets.only(bottom: PoraSpacing.lg),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: PoraSpacing.sm,
              children: [
                Text(l.remindEvery, style: PoraText.body),
                QuantityStepper(
                  label: '$days ${l.days}',
                  onDecrement: days > AddItemDefaults.remindDaysMin
                      ? () => setState(() => d.remindDays = days - 1)
                      : null,
                  onIncrement: days < AddItemDefaults.remindDaysMax
                      ? () => setState(() => d.remindDays = days + 1)
                      : null,
                ),
              ],
            ),
          ),
        const SizedBox(height: PoraSpacing.lg),
        Text(l.section, style: PoraText.bodyLarge),
        const SizedBox(height: PoraSpacing.sm),
        SectionSelector(
          value: d.section,
          isCustom:
              d.section.isNotEmpty &&
              !AddItemDefaults.sections.contains(d.section),
          onChanged: (v) => setState(() => d.section = v),
        ),
        gap,
        if (_family != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(PhosphorIconsRegular.bell),
            title: Text(l.notifyAboutItem, style: PoraText.bodyLarge),
            onTap: _notify,
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(PhosphorIconsRegular.trash),
          iconColor: c.danger,
          textColor: c.danger,
          title: Text(
            l.itemDetailDelete,
            style: PoraText.bodyLarge.copyWith(color: c.danger),
          ),
          onTap: _delete,
        ),
      ],
    );
  }
}
