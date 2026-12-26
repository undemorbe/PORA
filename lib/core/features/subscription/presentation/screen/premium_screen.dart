import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_plan.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/features/subscription/presentation/widgets/plan_tile.dart';
import 'package:pora/core/features/subscription/presentation/widgets/premium_how_card.dart';
import 'package:pora/core/features/subscription/presentation/widgets/premium_status_card.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/links/site_links.dart';
import 'package:pora/core/internal/links/uri_launcher.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';

/// Экран подписки: возможности Premium, тарифы и состояние подписки.
/// [source] — что привело на экран, для аналитики.
@RoutePage()
class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key, this.source = 'link'});

  final String source;

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  final SubscriptionStore _store = GetIt.I<SubscriptionStore>();
  late final ReactionDisposer _noticeReaction;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    unawaited(
      AnalyticsService.instance.logPaywallViewed(source: widget.source),
    );
    unawaited(_store.refresh());
    unawaited(_store.loadPlans());
    _noticeReaction = reaction((_) => _store.notice, _showNotice);
  }

  @override
  void dispose() {
    _noticeReaction();
    super.dispose();
  }

  void _showNotice(PremiumNotice? notice) {
    if (notice == null || !mounted) return;
    final l = context.l10n;
    PoraSnackbar.show(
      context,
      message: switch (notice) {
        PremiumNotice.activated => l.premiumNoticeActivated,
        PremiumNotice.pending => l.premiumNoticePending,
        PremiumNotice.delayed => l.premiumNoticeDelayed,
        PremiumNotice.otherAccount => l.premiumNoticeOtherAccount,
        PremiumNotice.nothingToRestore => l.premiumNoticeNothing,
        PremiumNotice.failed => l.premiumNoticeFailed,
      },
      type: switch (notice) {
        PremiumNotice.activated => PoraSnackType.success,
        PremiumNotice.failed ||
        PremiumNotice.otherAccount => PoraSnackType.failure,
        _ => PoraSnackType.info,
      },
    );
    _store.clearNotice();
  }

  Future<void> _open(String uri) async {
    try {
      await GetIt.I<IUriLauncher>().launchUri(uri: uri);
    } catch (e, s) {
      Logger.talker.warning('Link failed to open', e, s);
    }
  }

  /// Страница подписки в Google Play: отмена, смена тарифа и карты.
  void _manage() {
    final sku = _store.status?.productId ?? premiumProductId;
    _open(
      'https://play.google.com/store/account/subscriptions'
      '?sku=$sku&package=com.boris.pora',
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final muted = PoraText.small.copyWith(color: context.colors.textMuted);
    return Scaffold(
      body: SafeArea(
        child: Observer(
          builder: (_) {
            final status = _store.status;
            final showStatus =
                status != null && (status.premium || status.hasPaymentProblem);
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                PoraSpacing.screen,
                PoraSpacing.sm,
                PoraSpacing.screen,
                PoraSpacing.xxl,
              ),
              children: [
                ScreenBackHeader(title: l.premiumTitle),
                const Center(child: PoraMotion(PoraClip.premium, size: 184)),
                const SizedBox(height: PoraSpacing.sm),
                Text(l.premiumHeadline, style: PoraText.title),
                const SizedBox(height: PoraSpacing.xl),
                PoraRowsCard(
                  children: [
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.chatCircle,
                      label: l.premiumFeatureAi,
                      subtitle: l.premiumFeatureAiSub,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.listChecks,
                      label: l.premiumFeatureLists,
                      subtitle: status?.listsLimit == null
                          ? null
                          : l.premiumListsUsage(
                              status!.listsUsed,
                              status.listsLimit!,
                            ),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.calendarDots,
                      label: l.premiumFeatureWeekMenu,
                      subtitle: l.premiumFeatureWeekMenuSub,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.cookingPot,
                      label: l.premiumFeatureRecipes,
                      subtitle: l.premiumFeatureRecipesSub,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.chartBar,
                      label: l.insightsTitle,
                      subtitle: l.insightsEntrySubtitle,
                    ),
                  ],
                ),
                if (!showStatus) ...[
                  const SizedBox(height: PoraSpacing.md),
                  Text(l.premiumFreeKept, style: muted),
                ],
                const SizedBox(height: PoraSpacing.xl),
                if (showStatus)
                  PremiumStatusCard(status: status, onManage: _manage)
                else
                  ..._offer(context, muted),
                const SizedBox(height: PoraSpacing.xl),
                const PremiumHowCard(),
                const SizedBox(height: PoraSpacing.sm),
                TextButton(
                  onPressed: () => _open(SiteLinks.privacy),
                  child: Text(l.settingsPrivacy, style: muted),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _offer(BuildContext context, TextStyle muted) {
    final l = context.l10n;
    if (_store.billing == null) {
      return [
        Text(l.premiumUnavailable, style: muted, textAlign: TextAlign.center),
      ];
    }
    final plans = _store.plans;
    if (plans.isEmpty) {
      if (_store.plansLoading) {
        return const [PoraLoader(size: 88)];
      }
      return [
        Text(l.premiumPlansFailed, style: muted, textAlign: TextAlign.center),
        const SizedBox(height: PoraSpacing.md),
        PoraOutlineButton(label: l.retry, onPressed: _store.loadPlans),
      ];
    }
    final PremiumPlan plan = plans.firstWhere(
      (p) => p.id == _selectedId,
      orElse: () => plans.first,
    );
    final price = '${plan.price} / ${periodText(l, plan.period)}';
    return [
      for (final p in plans) ...[
        PlanTile(
          plan: p,
          selected: p.id == plan.id,
          onTap: () => setState(() => _selectedId = p.id),
        ),
        const SizedBox(height: PoraSpacing.sm),
      ],
      const SizedBox(height: PoraSpacing.sm),
      PoraPrimaryButton(
        label: plan.trialPeriod == null ? l.premiumSubscribe : l.premiumTryFree,
        isLoading: _store.busy,
        onPressed: _store.busy ? null : () => _store.buy(plan),
      ),
      const SizedBox(height: PoraSpacing.md),
      Text(
        plan.trialPeriod == null
            ? l.premiumTerms(price)
            : l.premiumTermsTrial(periodText(l, plan.trialPeriod!), price),
        style: muted,
        textAlign: TextAlign.center,
      ),
      TextButton(
        onPressed: _store.busy ? null : _store.restore,
        child: Text(l.premiumRestore),
      ),
    ];
  }
}
