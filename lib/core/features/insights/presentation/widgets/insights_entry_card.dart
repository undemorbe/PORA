import 'package:auto_route/auto_route.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';

/// Вход в инсайты. Они входят не в каждый тариф Premium: без доступа карточка
/// отмечена замком и ведёт на экран подписки.
class InsightsEntryCard extends StatelessWidget {
  const InsightsEntryCard({super.key});

  Future<void> _open(BuildContext context) async {
    final allowed = await ensurePremium(
      context,
      source: 'insights',
      feature: PremiumFeature.insights,
    );
    if (!allowed) return;
    if (context.mounted) await context.router.push(const InsightsRoute());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return PoraCard(
      onTap: () => _open(context),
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
          Observer(
            builder: (_) {
              // Пока подписка неизвестна, замок не показываем.
              final status = GetIt.I<SubscriptionStore>().status;
              return status == null || status.allows(PremiumFeature.insights)
                  ? const PoraChevron()
                  : Icon(
                      PhosphorIconsBold.lockSimple,
                      size: 20,
                      color: c.textMuted,
                      semanticLabel: l.premiumTitle,
                    );
            },
          ),
        ],
      ),
    );
  }
}
