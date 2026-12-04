import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/catalog/domain/product_catalog.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Пустой экран или ошибка: что случилось и одно действие.
class PoraMessage extends StatelessWidget {
  const PoraMessage({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ProductArt(ProductCatalog.fallback, size: 96),
          const SizedBox(height: PoraSpacing.lg),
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
