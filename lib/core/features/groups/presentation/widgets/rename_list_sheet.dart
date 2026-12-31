import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Новое название списка. `true` — список переименован.
Future<bool> showRenameListSheet(
  BuildContext context, {
  required String listId,
  required String name,
}) async {
  if (!await ConnectivityGuard.checkWrite(context) || !context.mounted) {
    return false;
  }
  final renamed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RenameListSheet(listId: listId, name: name),
  );
  return renamed ?? false;
}

class _RenameListSheet extends StatefulWidget {
  const _RenameListSheet({required this.listId, required this.name});

  final String listId;
  final String name;

  @override
  State<_RenameListSheet> createState() => _RenameListSheetState();
}

class _RenameListSheetState extends State<_RenameListSheet> {
  // Старое название выделено: его можно сразу заменить или поправить.
  late final _controller = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.name,
      selection: TextSelection(baseOffset: 0, extentOffset: widget.name.length),
    ),
  );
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
    if (name == widget.name) return Navigator.of(context).pop(false);
    setState(() {
      _busy = true;
      _failure = null;
    });
    final failure = await GetIt.I<GroupsStore>().renameList(
      widget.listId,
      name,
    );
    if (!mounted) return;
    if (failure == null) return Navigator.of(context).pop(true);
    setState(() {
      _busy = false;
      _failure = failure;
    });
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
            Text(l.renameList, style: PoraText.heading),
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
            const SizedBox(height: PoraSpacing.lg),
            ElevatedButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.save),
            ),
          ],
        ),
      ),
    );
  }
}
