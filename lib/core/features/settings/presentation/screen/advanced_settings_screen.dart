import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/tip_topics_editor.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Настройки помощника: темы советов и своя модель.
@RoutePage()
class AdvancedSettingsPage extends StatelessWidget {
  const AdvancedSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            PoraSpacing.lg,
            PoraSpacing.sm,
            PoraSpacing.lg,
            PoraSpacing.xxl,
          ),
          children: [
            ScreenBackHeader(title: l.advancedSettings),
            const SizedBox(height: PoraSpacing.lg),
            PoraRowsCard(
              children: [
                PoraSettingRow(
                  icon: PhosphorIconsRegular.robot,
                  label: l.aiConfigRow,
                  subtitle: l.aiConfigRowSubtitle,
                  trailing: const PoraChevron(),
                  onTap: () async {
                    if (await ensurePremium(context, source: 'ai_config') &&
                        context.mounted) {
                      await context.router.push(const AiConfigRoute());
                    }
                  },
                ),
                if (kDebugMode) ...[
                  PoraSettingRow(
                    icon: PhosphorIconsRegular.key,
                    label: l.resync,
                    subtitle: l.pushToken,
                    onTap: () => syncDeviceToken(force: true),
                  ),
                  PoraSettingRow(
                    icon: PhosphorIconsRegular.broadcast,
                    label: l.liveActivityTestRow,
                    onTap: () =>
                        NotificationService.instance.importantReminder.show(
                          itemId: 'live-activity-test',
                          productName: l.liveActivityTestSample,
                          fromUser: 'PORA',
                        ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: PoraSpacing.xxl),
            SectionLabel(l.tipTopicsSectionTitle),
            const TipTopicsEditor(),
          ],
        ),
      ),
    );
  }
}
