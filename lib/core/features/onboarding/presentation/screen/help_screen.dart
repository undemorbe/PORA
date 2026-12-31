import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Помощь: повтор подсказок и ответы на частые вопросы.
@RoutePage()
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const replayHintsKey = ValueKey('help-replay-hints');
  static ValueKey<String> answerKey(int index) =>
      ValueKey('help-answer-$index');

  static List<(String, String)> _faq(AppLocalizations l) => [
    (l.helpFaqAddManyQ, l.helpFaqAddManyA),
    (l.helpFaqRecipeQ, l.helpFaqRecipeA),
    (l.helpFaqBoughtQ, l.helpFaqBoughtA),
    (l.helpFaqBoughtGoneQ, l.helpFaqBoughtGoneA),
    (l.helpFaqSetsQ, l.helpFaqSetsA),
    (l.helpFaqShareQ, l.helpFaqShareA),
    (l.helpFaqShopModeQ, l.helpFaqShopModeA),
    (l.helpFaqPoraQ, l.helpFaqPoraA),
    (l.helpFaqPremiumQ, l.helpFaqPremiumA),
    (l.helpFaqOfflineQ, l.helpFaqOfflineA),
    (l.helpFaqDeleteAccountQ, l.helpFaqDeleteAccountA),
  ];

  Future<void> _replayHints(BuildContext context) async {
    await GetIt.I<HintTourPrefs>().reset();
    if (!context.mounted) return;
    PoraSnackbar.show(
      context,
      message: context.l10n.helpReplayHintsDone,
      type: PoraSnackType.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final faq = _faq(l);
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
            ScreenBackHeader(title: l.helpTitle),
            const SizedBox(height: PoraSpacing.lg),
            PoraRowsCard(
              children: [
                PoraSettingRow(
                  key: replayHintsKey,
                  icon: PhosphorIconsRegular.lightbulb,
                  label: l.helpReplayHints,
                  subtitle: l.helpReplayHintsSubtitle,
                  onTap: () => _replayHints(context),
                ),
              ],
            ),
            const SizedBox(height: PoraSpacing.xl),
            SectionLabel(l.helpFaqTitle),
            PoraRowsCard(
              children: [
                for (final (i, (question, answer)) in faq.indexed)
                  _FaqTile(
                    question: question,
                    answer: answer,
                    answerKey: answerKey(i),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({
    required this.question,
    required this.answer,
    required this.answerKey,
  });

  final String question;
  final String answer;
  final Key answerKey;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: PoraSpacing.lg),
      childrenPadding: const EdgeInsets.fromLTRB(
        PoraSpacing.lg,
        0,
        PoraSpacing.lg,
        PoraSpacing.md,
      ),
      expandedAlignment: Alignment.centerLeft,
      title: Text(question, style: PoraText.itemTitle),
      children: [
        Text(
          answer,
          key: answerKey,
          style: PoraText.subtitle.copyWith(color: context.colors.textMuted),
        ),
      ],
    );
  }
}
