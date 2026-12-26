import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

enum LogoutChoice { keepQuickSignIn, forgetAccount }

/// Спрашивает, оставить ли быстрый вход; `null` — передумали выходить.
Future<LogoutChoice?> askLogoutChoice(BuildContext context) =>
    showDialog<LogoutChoice>(
      context: context,
      builder: (dialogContext) {
        final c = context.colors;
        final l = context.l10n;
        void close([LogoutChoice? choice]) =>
            Navigator.of(dialogContext).pop(choice);
        return AlertDialog(
          backgroundColor: c.surface,
          scrollable: true,
          title: Text(
            l.logoutTitle,
            style: PoraText.title.copyWith(color: c.ink),
          ),
          content: Text(
            l.logoutKeepBody,
            style: PoraText.body.copyWith(color: c.ink),
          ),
          actions: [
            TextButton(onPressed: close, child: Text(l.cancel)),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: c.danger),
              onPressed: () => close(LogoutChoice.forgetAccount),
              child: Text(l.logoutForget),
            ),
            TextButton(
              onPressed: () => close(LogoutChoice.keepQuickSignIn),
              child: Text(l.logoutKeep),
            ),
          ],
        );
      },
    );
