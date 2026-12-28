import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/item_sets/domain/builtin_item_sets.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_store.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/deletion_dialogue.dart';
import 'package:pora/core/internal/widgets/offline_note.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_checkbox.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Лист наборов для списка [listId].
Future<void> showItemSetsSheet(
  BuildContext context, {
  required String listId,
  required ListStore listStore,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => ItemSetsBody(listId: listId, listStore: listStore),
);

/// Редактор набора; [editing] == null — новый набор.
Future<void> showItemSetEditor(
  BuildContext context, {
  required String? familyId,
  required List<ItemSetLine> initial,
  ItemSetEntity? editing,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: ItemSetEditor(
      familyId: familyId,
      initial: initial,
      editing: editing,
    ),
  ),
);

/// Лист выбора набора: свои сверху, встроенные ниже.
class ItemSetsBody extends StatefulWidget {
  const ItemSetsBody({
    super.key,
    required this.listId,
    required this.listStore,
  });

  final String listId;
  final ListStore listStore;

  @override
  State<ItemSetsBody> createState() => _ItemSetsBodyState();
}

class _ItemSetsBodyState extends State<ItemSetsBody> {
  final _store = GetIt.I<ItemSetsStore>();
  ItemSetEntity? _open;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  /// «Личный» или название общего списка семьи.
  String _owner(BuildContext context, ItemSetEntity set) {
    final fid = set.familyId;
    if (fid == null) return context.l10n.itemSetsPersonal;
    if (!GetIt.I.isRegistered<GroupsStore>()) return '';
    return GetIt.I<GroupsStore>().groups
            .where((g) => g.familyId == fid)
            .firstOrNull
            ?.list
            .name ??
        '';
  }

  Future<void> _manage(ItemSetEntity set) async {
    final l = context.l10n;
    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(PhosphorIconsRegular.pencilSimple),
              title: Text(l.itemSetsEdit, style: PoraText.bodyLarge),
              onTap: () => Navigator.pop(context, 'edit'),
            ),
            ListTile(
              leading: Icon(
                PhosphorIconsRegular.trash,
                color: context.colors.danger,
              ),
              title: Text(
                l.itemSetsDelete,
                style: PoraText.bodyLarge.copyWith(
                  color: context.colors.danger,
                ),
              ),
              onTap: () => Navigator.pop(context, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await showItemSetEditor(
        context,
        familyId: set.familyId,
        initial: set.lines,
        editing: set,
      );
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (_) => DeletionDialogue(
        title: l.itemSetsDeleteConfirm(set.name),
        actionLabel: l.itemSetsDelete,
        onDelete: () => _delete(set),
      ),
    );
  }

  Future<void> _delete(ItemSetEntity set) async {
    final l = context.l10n;
    if (!await ConnectivityGuard.checkWrite(context)) return;
    final res = await _store.delete(set.id);
    if (res.isLeft && mounted) {
      PoraSnackbar.failure(context, res.left, title: l.changeFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    if (open != null) {
      return _SetDetails(
        set: open,
        listId: widget.listId,
        listStore: widget.listStore,
        onBack: () => setState(() => _open = null),
      );
    }
    final l = context.l10n;
    final c = context.colors;
    final builtin = BuiltinItemSets.all(l);
    return SafeArea(
      top: false,
      child: Observer(
        builder: (context) => ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(PoraSpacing.lg),
          children: [
            Text(l.itemSetsTitle, style: PoraText.title),
            const SizedBox(height: PoraSpacing.md),
            const OfflineNote(),
            SectionLabel(l.itemSetsMine),
            if (_store.isLoading && _store.own.isEmpty)
              const Padding(
                padding: EdgeInsets.all(PoraSpacing.lg),
                child: Center(child: CircularProgressIndicator.adaptive()),
              )
            else if (_store.failure != null && _store.own.isEmpty)
              PoraErrorCard(
                FailureText.of(l, _store.failure!, title: l.itemSetsLoadFailed),
                onRetry: _store.load,
              )
            else if (_store.own.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: PoraSpacing.xs,
                  vertical: PoraSpacing.sm,
                ),
                child: Text(
                  l.itemSetsEmpty,
                  style: PoraText.subtitle.copyWith(color: c.textMuted),
                ),
              ),
            for (final set in _store.own)
              _SetTile(
                set: set,
                subtitle: _owner(context, set),
                onTap: () => setState(() => _open = set),
                onLongPress: () => _manage(set),
              ),
            const SizedBox(height: PoraSpacing.lg),
            SectionLabel(l.itemSetsBuiltin),
            for (final set in builtin)
              _SetTile(
                set: set,
                subtitle: set.lines.map((x) => x.name).join(', '),
                onTap: () => setState(() => _open = set),
              ),
          ],
        ),
      ),
    );
  }
}

class _SetTile extends StatelessWidget {
  const _SetTile({
    required this.set,
    required this.subtitle,
    required this.onTap,
    this.onLongPress,
  });

  final ItemSetEntity set;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: PoraSpacing.xs),
    title: Text(
      set.name,
      style: PoraText.bodyLarge,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    subtitle: subtitle.isEmpty
        ? null
        : Text(
            subtitle,
            style: PoraText.caption.copyWith(color: context.colors.textMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
    trailing: const Icon(PhosphorIconsRegular.caretRight, size: 20),
    onTap: onTap,
    onLongPress: onLongPress,
  );
}

/// Товары набора с галочками; уже ждущие покупки сняты.
class _SetDetails extends StatefulWidget {
  const _SetDetails({
    required this.set,
    required this.listId,
    required this.listStore,
    required this.onBack,
  });

  final ItemSetEntity set;
  final String listId;
  final ListStore listStore;
  final VoidCallback onBack;

  @override
  State<_SetDetails> createState() => _SetDetailsState();
}

class _SetDetailsState extends State<_SetDetails> {
  late final Set<int> _already = widget.set.alreadyToBuy(
    widget.listStore.items,
  );
  late final Set<int> _picked = {
    for (var i = 0; i < widget.set.lines.length; i++)
      if (!_already.contains(i)) i,
  };
  bool _busy = false;

  void _toggle(int i) =>
      setState(() => _picked.contains(i) ? _picked.remove(i) : _picked.add(i));

  Future<void> _add() async {
    final l = context.l10n;
    if (!await ConnectivityGuard.checkWrite(context)) return;
    setState(() => _busy = true);
    final lines = [
      for (final i in _picked.toList()..sort()) widget.set.lines[i],
    ];
    final res = await GetIt.I<ItemSetsStore>().apply(
      listId: widget.listId,
      lines: lines,
      builtin: widget.set.builtin,
    );
    if (res.isRight) {
      await widget.listStore.getConcreteList(lid: widget.listId);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.isLeft) {
      PoraSnackbar.failure(context, res.left, title: l.changeFailed);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).maybePop();
    PoraSnackbar.showOn(
      messenger,
      message: l.itemSetsAdded(lines.length),
      type: PoraSnackType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final lines = widget.set.lines;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              PoraSpacing.xs,
              PoraSpacing.sm,
              PoraSpacing.lg,
              0,
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(PhosphorIconsRegular.caretLeft, size: 24),
                ),
                Expanded(
                  child: Text(
                    widget.set.name,
                    style: PoraText.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: PoraSpacing.sm),
              children: [
                for (var i = 0; i < lines.length; i++)
                  ListTile(
                    onTap: () => _toggle(i),
                    leading: PoraCheckbox(
                      checked: _picked.contains(i),
                      onTap: () => _toggle(i),
                    ),
                    title: Text(lines[i].name, style: PoraText.bodyLarge),
                    subtitle: Text(
                      _already.contains(i)
                          ? l.itemSetsAlready
                          : '${lines[i].quantity} ${lines[i].unit}',
                      style: PoraText.caption.copyWith(color: c.textMuted),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(PoraSpacing.lg),
            child: PoraPrimaryButton(
              label: l.itemSetsAddCount(_picked.length),
              isLoading: _busy,
              onPressed: _picked.isEmpty || _busy ? null : _add,
            ),
          ),
        ],
      ),
    );
  }
}

/// Создание и изменение набора: название и состав одной строкой.
class ItemSetEditor extends StatefulWidget {
  const ItemSetEditor({
    super.key,
    required this.familyId,
    required this.initial,
    this.editing,
  });

  /// Семья для нового набора; `null` — личный.
  final String? familyId;
  final List<ItemSetLine> initial;
  final ItemSetEntity? editing;

  @override
  State<ItemSetEditor> createState() => _ItemSetEditorState();
}

class _ItemSetEditorState extends State<ItemSetEditor> {
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  late final _items = TextEditingController(
    text: ItemSetLine.toText(widget.initial),
  );
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _items.dispose();
    super.dispose();
  }

  bool get _valid =>
      _name.text.trim().isNotEmpty && ItemSetLine.parse(_items.text).isNotEmpty;

  Future<void> _save() async {
    final l = context.l10n;
    if (!await ConnectivityGuard.checkWrite(context)) return;
    setState(() => _busy = true);
    final editing = widget.editing;
    final res = await GetIt.I<ItemSetsStore>().save(
      id: editing?.id,
      name: _name.text.trim(),
      familyId: editing == null ? widget.familyId : editing.familyId,
      lines: ItemSetLine.parse(_items.text),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (res.isLeft) {
      final f = res.left;
      final limit =
          f is ApiFailure && f.code == ApiErrorCode.itemSetLimitReached;
      if (limit) {
        PoraSnackbar.show(
          context,
          message: l.itemSetsLimit,
          type: PoraSnackType.failure,
        );
      } else {
        PoraSnackbar.failure(context, f, title: l.changeFailed);
      }
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).maybePop();
    PoraSnackbar.showOn(
      messenger,
      message: l.itemSetsSaved,
      type: PoraSnackType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(PoraSpacing.lg),
        children: [
          Text(
            widget.editing == null ? l.itemSetsSave : l.itemSetsEdit,
            style: PoraText.title,
          ),
          const SizedBox(height: PoraSpacing.lg),
          TextField(
            controller: _name,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.itemSetsName),
          ),
          const SizedBox(height: PoraSpacing.sm),
          TextField(
            controller: _items,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.itemSetsItems),
          ),
          const SizedBox(height: PoraSpacing.lg),
          PoraPrimaryButton(
            label: l.itemSetsSaveAction,
            isLoading: _busy,
            onPressed: _valid && !_busy ? _save : null,
          ),
        ],
      ),
    );
  }
}
