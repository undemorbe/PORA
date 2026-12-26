import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
import 'package:pora/core/features/subscription/presentation/store_texts.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';

/// Действующая подписка: до какого числа, продлится ли, нет ли проблем
/// с оплатой.
class PremiumStatusCard extends StatelessWidget {
  const PremiumStatusCard({
    super.key,
    required this.status,
    required this.onManage,
  });

  final SubscriptionEntity status;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final expiresAt = status.expiresAt;
    final date = expiresAt == null
        ? null
        : DateFormat.yMMMMd(Localizations.localeOf(context).languageCode)
              .format(expiresAt.toLocal());
    return Column(
      children: [
        PoraRowsCard(
          children: [
            if (status.hasPaymentProblem)
              PoraSettingRow(
                icon: PhosphorIconsRegular.warningCircle,
                label: l.premiumPaymentProblem,
                subtitle: l.paymentProblemHint,
                danger: true,
              )
            else
              PoraSettingRow(
                icon: PhosphorIconsRegular.checkCircle,
                label: status.planName == null
                    ? l.premiumActive
                    : l.premiumActivePlan(status.planName!),
                subtitle: status.shared
                    ? l.premiumShared
                    : date == null
                    ? null
                    : status.autoRenewing
                    ? l.premiumRenewsOn(date)
                    : l.premiumActiveUntil(date),
              ),
            if (status.aiBudgetLeft != null)
              PoraSettingRow(
                icon: PhosphorIconsRegular.chatCircle,
                label: l.premiumAiLeft(status.aiBudgetLeft!),
                subtitle: l.premiumAiLeftSub,
              ),
          ],
        ),
        if (status.isFromGooglePlay && mentionsGooglePlay) ...[
          const SizedBox(height: PoraSpacing.md),
          PoraOutlineButton(label: l.premiumManage, onPressed: onManage),
        ],
      ],
    );
  }
}
