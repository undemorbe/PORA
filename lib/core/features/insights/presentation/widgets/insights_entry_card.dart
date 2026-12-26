import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';

/// Вход в инсайты: подписанная карточка вместо одинокой иконки.
class InsightsEntryCard extends StatelessWidget {
  const InsightsEntryCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return PoraCard(
      onTap: onTap,
      padding: const EdgeInsets.all(PoraSpacing.lg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.primaryTint,
              borderRadius: PoraRadii.input,
            ),
            child: Icon(PhosphorIconsBold.chartBar, size: 24, color: c.primary),
          ),
          const SizedBox(width: PoraSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.insightsTitle, style: PoraText.itemTitle),
                Text(
                  l.insightsEntrySubtitle,
                  style: PoraText.small.copyWith(color: c.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: PoraSpacing.sm),
          const PoraChevron(),
        ],
      ),
    );
  }
}
