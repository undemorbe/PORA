import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Перехватывает «Назад» на главном экране: вместо мгновенного закрытия
/// спрашивает подтверждение (если оно не выключено в настройках).
class ExitConfirmScope extends StatefulWidget {
  const ExitConfirmScope({
    super.key,
    required this.prefs,
    required this.onExit,
    required this.child,
  });

  final ExitConfirmPrefs prefs;

  /// Закрыть приложение (в проде — `SystemNavigator.pop`).
  final Future<void> Function() onExit;
  final Widget child;

  @override
  State<ExitConfirmScope> createState() => _ExitConfirmScopeState();
}

class _ExitConfirmScopeState extends State<ExitConfirmScope> {
  bool _asking = false;

  Future<void> _onBack(bool didPop, Object? _) async {
    if (didPop || _asking) return;
    _asking = true;
    try {
      if (await widget.prefs.isEnabled() && !await _confirm()) return;
      await widget.onExit();
    } finally {
      _asking = false;
    }
  }

  Future<bool> _confirm() async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const _ExitDialog(),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: _onBack,
    child: widget.child,
  );
}

class _ExitDialog extends StatelessWidget {
  const _ExitDialog();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return AlertDialog(
      backgroundColor: c.surface,
      title: Text(
        l.exitConfirmTitle,
        style: PoraText.title.copyWith(color: c.ink),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.exitConfirmAction),
        ),
      ],
    );
  }
}
