import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/presentation/store_texts.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Как устроена подписка: отмена, привязка к аккаунту, кому она действует.
class PremiumHowCard extends StatelessWidget {
  const PremiumHowCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(l.premiumHowTitle),
        PoraRowsCard(
          children: [
            PoraSettingRow(
              icon: PhosphorIconsRegular.calendarX,
              label: l.premiumHowCancel,
              subtitle: l.cancelSubscriptionHint,
            ),
            PoraSettingRow(
              icon: PhosphorIconsRegular.userCircle,
              label: l.premiumHowAccount,
              subtitle: l.premiumHowAccountSub,
            ),
            PoraSettingRow(
              icon: PhosphorIconsRegular.usersThree,
              label: l.premiumHowPersonal,
              subtitle: l.premiumHowPersonalSub,
            ),
          ],
        ),
      ],
    );
  }
}
