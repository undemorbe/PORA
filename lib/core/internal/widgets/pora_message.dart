import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';

/// Пустой экран или ошибка: что случилось и одно действие.
class PoraMessage extends StatelessWidget {
  const PoraMessage({
    super.key,
    required this.clip,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final PoraClip clip;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PoraMotion(clip),
          const SizedBox(height: PoraSpacing.sm),
          Text(title, style: PoraText.heading, textAlign: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: PoraSpacing.xs),
            Text(
              subtitle!,
              style: PoraText.subtitle.copyWith(
                color: context.colors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: PoraSpacing.xl),
            ElevatedButton(
              onPressed: onAction,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, PoraSizes.buttonHeight),
              ),
              child: Text(actionLabel!),
            ),
          ],
          if (secondaryLabel != null) ...[
            const SizedBox(height: PoraSpacing.sm),
            TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
          ],
        ],
      ),
    );
  }
}
