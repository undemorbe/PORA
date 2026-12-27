import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/subscription/presentation/store_texts.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Двойное подтверждение удаления аккаунта (требование Google Play: удаление
/// должно быть доступно внутри приложения). Данные стираются через 7 дней,
/// вход до этого срока отменяет удаление.
Future<bool> confirmDeleteAccount(BuildContext context) async {
  final l = context.l10n;
  final understood = await _ask(
    context,
    title: l.deleteAccountTitle,
    body: l.deleteAccountWarning,
    action: l.socialContinue,
  );
  if (!understood || !context.mounted) return false;
  return _ask(
    context,
    title: l.deleteAccountConfirmTitle,
    body: l.deleteAccountConfirmBody,
    action: l.settingsDeleteAccount,
  );
}

Future<bool> _ask(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final c = context.colors;
      return AlertDialog(
        backgroundColor: c.surface,
        scrollable: true,
        title: Text(title, style: PoraText.title.copyWith(color: c.ink)),
        content: Text(body, style: PoraText.body.copyWith(color: c.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: c.danger),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(action),
          ),
        ],
      );
    },
  );
  return ok ?? false;
}
