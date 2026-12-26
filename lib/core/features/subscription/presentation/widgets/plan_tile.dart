import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_plan.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Период Google Play (`P7D`, `P1M`, `P1Y`) словами: «7 дней», «месяц», «год».
String periodText(AppLocalizations l, String period) {
  final match = RegExp(r'^P(\d+)([DWMY])$').firstMatch(period);
  if (match == null) return period;
  final count = int.parse(match[1]!);
  return switch (match[2]) {
    'D' => l.periodDays(count),
    'W' => l.periodDays(count * 7),
    'M' => l.periodMonths(count),
    _ => l.periodYears(count),
  };
}

/// Карточка тарифа: название, цена за период, запас запросов к AI и бесплатный период, если он есть.
class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final PremiumPlan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final trial = plan.trialPeriod;
    final details = plan.details;
    final price = '${plan.price} / ${periodText(l, plan.period)}';
    final muted = PoraText.small.copyWith(color: c.textMuted);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(PoraSpacing.lg),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: PoraRadii.card,
            border: Border.all(
              color: selected ? c.primary : c.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              PhosphorIcon(
                selected
                    ? PhosphorIconsFill.checkCircle
                    : PhosphorIconsRegular.circle,
                color: selected ? c.primary : c.textSubtle,
              ),
              const SizedBox(width: PoraSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      details?.name ?? price,
                      style: PoraText.itemTitle.copyWith(color: c.ink),
                    ),
                    if (details != null) ...[
                      Text(price, style: PoraText.body.copyWith(color: c.ink)),
                      Text(l.premiumPlanAi(details.aiRequests), style: muted),
                    ],
                    if (trial != null)
                      Text(
                        l.premiumTrial(periodText(l, trial)),
                        style: PoraText.small.copyWith(color: c.primary),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
