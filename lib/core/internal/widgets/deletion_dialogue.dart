import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Подтверждение необратимого действия. Кнопка называет само действие.
class DeletionDialogue extends StatelessWidget {
  const DeletionDialogue({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onDelete,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Text(title, style: PoraText.bodyLarge),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: context.colors.ink),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDelete();
          },
          style: TextButton.styleFrom(foregroundColor: context.colors.danger),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
