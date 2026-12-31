import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Новый список: название и «общий / только мой». Отсюда же — вход по коду.
/// Возвращает id созданного списка.
Future<String?> showCreateGroupSheet(
  BuildContext context, {
  required GroupsStore store,
}) async {
  if (!await ConnectivityGuard.checkWrite(context) || !context.mounted) {
    return null;
  }
  final router = context.router;
  final result = await showModalBottomSheet<_SheetResult>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CreateGroupSheet(store: store),
  );
  if (result?.join ?? false) {
    await router.push(InvitationConnectRoute(linkCode: ''));
  }
  return result?.listId;
}

typedef _SheetResult = ({String? listId, bool join});

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet({required this.store});
  final GroupsStore store;

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _controller = TextEditingController();
  bool _shared = true;
  bool _busy = false;
  Failure? _failure;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    // Лимит проверяем здесь, а не перед шторкой: вход по коду бесплатный.
    if (!await ensureCanCreateList(context)) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    final listId = await widget.store.createGroup(name: name, shared: _shared);
    if (!mounted) return;
    if (listId != null) {
      Navigator.of(context).pop<_SheetResult>((listId: listId, join: false));
    } else {
      setState(() {
        _busy = false;
        _failure =
            widget.store.failure ?? const UnexpectedFailure('no list id');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.newList, style: PoraText.heading),
            const SizedBox(height: PoraSpacing.lg),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                hintText: l.listNamePlaceholder,
                counterText: '',
                errorText: switch (_failure) {
                  null => null,
                  final f => FailureText.of(
                    l,
                    f,
                    title: l.changeFailed,
                  ).line(l),
                },
                errorMaxLines: 4,
              ),
            ),
            SwitchListTile(
              value: _shared,
              onChanged: (v) => setState(() => _shared = v),
              contentPadding: EdgeInsets.zero,
              title: Text(l.sharedList, style: PoraText.bodyLarge),
              subtitle: Text(
                l.sharedListHint,
                style: PoraText.caption.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: PoraSpacing.sm),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.familiesCreate),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pop<_SheetResult>((listId: null, join: true)),
              child: Text(l.haveInviteCode),
            ),
          ],
        ),
      ),
    );
  }
}
