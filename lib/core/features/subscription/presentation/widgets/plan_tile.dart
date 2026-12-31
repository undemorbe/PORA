import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/plan_details.dart';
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

/// Карточка тарифа: название, цена за период, что входит и бесплатный период,
/// если он есть.
class PlanTile extends StatelessWidget {
  const PlanTile({
    super.key,
    required this.plan,
    required this.selected,
    required this.onTap,
    this.popular = false,
  });

  final PremiumPlan plan;
  final bool selected;
  final bool popular;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final trial = plan.trialPeriod;
    final details = plan.details;
    final price = '${plan.price} / ${periodText(l, plan.period)}';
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
                    Wrap(
                      spacing: PoraSpacing.sm,
                      runSpacing: PoraSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          details?.name ?? price,
                          style: PoraText.itemTitle.copyWith(color: c.ink),
                        ),
                        if (popular)
                          _PlanBadge(
                            label: l.premiumPopular,
                            background: c.primary,
                            foreground: c.onPrimary,
                          ),
                      ],
                    ),
                    if (details != null) ...[
                      Text(price, style: PoraText.body.copyWith(color: c.ink)),
                    ],
                    if (trial != null) ...[
                      const SizedBox(height: PoraSpacing.xs),
                      _PlanBadge(
                        label: l.premiumTrial(periodText(l, trial)),
                        background: c.primaryTint,
                        foreground: c.primaryDark,
                        icon: PhosphorIconsFill.gift,
                      ),
                    ],
                    if (details != null)
                      for (final line in _included(l, details)) _Included(line),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static List<String> _included(AppLocalizations l, PlanDetails details) => [
    l.premiumPlanAi(details.aiRequests),
    if (details.weekMenu) l.premiumFeatureWeekMenu,
    if (details.insights) l.insightsTitle,
    if (details.members > 1) l.premiumPlanFamily(details.members),
  ];
}

class _PlanBadge extends StatelessWidget {
  const _PlanBadge({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: PoraSpacing.sm,
        vertical: PoraSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: PoraRadii.pill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            PhosphorIcon(icon!, size: 13, color: foreground),
            const SizedBox(width: PoraSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: PoraText.micro.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class _Included extends StatelessWidget {
  const _Included(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: PoraSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PhosphorIcon(PhosphorIconsBold.check, size: 16, color: c.primary),
          const SizedBox(width: PoraSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: PoraText.small.copyWith(color: c.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
