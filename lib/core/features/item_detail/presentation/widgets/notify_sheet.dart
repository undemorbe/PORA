import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/item_detail/presentation/store/item_details_store.dart';
import 'package:pora/core/internal/extensions/color_parser.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/pora_avatar.dart';

/// Bottom-sheet отправки уведомления о товаре.
///
/// Никого из [candidates] не выбрали — уведомление получат все.
Future<bool?> showNotifySheet(
  BuildContext context, {
  required ItemDetailsStore store,
  required String itemName,
  required List<MemberEntity> candidates,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) =>
        _NotifySheet(store: store, itemName: itemName, candidates: candidates),
  );
}

class _NotifySheet extends StatefulWidget {
  const _NotifySheet({
    required this.store,
    required this.itemName,
    required this.candidates,
  });

  final ItemDetailsStore store;
  final String itemName;
  final List<MemberEntity> candidates;

  @override
  State<_NotifySheet> createState() => _NotifySheetState();
}

class _NotifySheetState extends State<_NotifySheet> {
  final TextEditingController _messageController = TextEditingController();

  /// user id → отмечен.
  final Set<String> _selectedIds = <String>{};
  bool _busy = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _toggleMember(MemberEntity m) {
    setState(() {
      if (_selectedIds.contains(m.id)) {
        _selectedIds.remove(m.id);
      } else {
        _selectedIds.add(m.id);
      }
    });
  }

  Future<void> _send() async {
    if (_busy) return;
    setState(() => _busy = true);
    final to = _selectedIds.isEmpty ? null : _selectedIds.toList();
    final ok = await widget.store.notify(
      to: to,
      message: _messageController.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pop(ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final insets = MediaQuery.of(context).viewInsets;
    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          PoraSpacing.screen,
          PoraSpacing.xl,
          PoraSpacing.screen,
          PoraSpacing.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.notify, style: PoraText.title),
              const SizedBox(height: PoraSpacing.lg),

              Text(
                l.notifyRecipients,
                style: PoraText.overline.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: PoraSpacing.sm),
              _EveryoneChip(
                selected: _selectedIds.isEmpty,
                onTap: () => setState(_selectedIds.clear),
                label: l.notifyEveryone,
              ),
              const SizedBox(height: PoraSpacing.sm),
              Wrap(
                spacing: PoraSpacing.sm,
                runSpacing: PoraSpacing.sm,
                children: [
                  for (final m in widget.candidates)
                    _MemberChip(
                      member: m,
                      selected: _selectedIds.contains(m.id),
                      onTap: () => _toggleMember(m),
                    ),
                ],
              ),
              const SizedBox(height: PoraSpacing.lg),

              Text(
                l.notifyMessageLabel,
                style: PoraText.overline.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              const SizedBox(height: PoraSpacing.sm),
              TextField(
                controller: _messageController,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText: l.notifyHint(widget.itemName),
                ),
              ),
              const SizedBox(height: PoraSpacing.xl),

              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(false),
                      child: Text(l.cancel),
                    ),
                  ),
                  const SizedBox(width: PoraSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _busy ? null : _send,
                      child: _busy
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: context.colors.onPrimary,
                              ),
                            )
                          : Text(l.notifySend),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EveryoneChip extends StatelessWidget {
  const _EveryoneChip({
    required this.selected,
    required this.onTap,
    required this.label,
  });

  final bool selected;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: PoraSpacing.md,
          vertical: PoraSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? context.colors.primaryTint : Colors.transparent,
          border: Border.all(
            color: selected ? context.colors.primary : context.colors.border,
          ),
          borderRadius: PoraRadii.pill,
        ),
        child: Text(
          label,
          style: PoraText.button.copyWith(
            color: selected ? context.colors.primaryDark : context.colors.ink,
          ),
        ),
      ),
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({
    required this.member,
    required this.selected,
    required this.onTap,
  });

  final MemberEntity member;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          PoraSpacing.xs,
          PoraSpacing.xs,
          PoraSpacing.md,
          PoraSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected ? context.colors.primaryTint : Colors.transparent,
          border: Border.all(
            color: selected ? context.colors.primary : context.colors.border,
          ),
          borderRadius: PoraRadii.pill,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PoraAvatar(
              initial: member.name.isEmpty ? '?' : member.name[0],
              color: memberColor(member, 0),
              size: 24,
              imageUrl: member.imageUrl,
            ),
            const SizedBox(width: PoraSpacing.sm),
            Text(member.name, style: PoraText.body),
          ],
        ),
      ),
    );
  }
}
