import 'dart:async';

import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_plan.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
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
import 'package:pora/core/internal/widgets/section_label.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';

/// Экран подписки: возможности Premium, тарифы и состояние подписки.
/// [source] — что привело на экран, для аналитики; [feature] — функция,
/// которой не хватило.
@RoutePage()
class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key, this.source = 'link', this.feature});

  final String source;
  final PremiumFeature? feature;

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
        PremiumNotice.otherGoogleAccount => l.premiumNoticeOtherGoogle,
        PremiumNotice.failed => l.premiumNoticeFailed,
      },
      type: switch (notice) {
        PremiumNotice.activated => PoraSnackType.success,
        PremiumNotice.failed ||
        PremiumNotice.otherGoogleAccount ||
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
                      subtitle: _withPlans(
                        l.premiumFeatureWeekMenuSub,
                        PremiumFeature.weekMenu,
                      ),
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.cookingPot,
                      label: l.premiumFeatureRecipes,
                      subtitle: l.premiumFeatureRecipesSub,
                    ),
                    PoraSettingRow(
                      icon: PhosphorIconsRegular.chartBar,
                      label: l.insightsTitle,
                      subtitle: _withPlans(
                        l.insightsEntrySubtitle,
                        PremiumFeature.insights,
                      ),
                    ),
                  ],
                ),
                if (!showStatus) ...[
                  const SizedBox(height: PoraSpacing.md),
                  Text(l.premiumFreeKept, style: muted),
                ],
                const SizedBox(height: PoraSpacing.xl),
                if (showStatus) ...[
                  PremiumStatusCard(status: status, onManage: _manage),
                  ..._changePlan(context, status, muted),
                ] else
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
        PoraErrorCard(
          FailureText(
            l.premiumPlansFailed,
            l.errorNetworkHint,
            FailureRemedy.retry,
          ),
          onRetry: _store.loadPlans,
        ),
      ];
    }
    return [
      ..._choice(
        plans,
        muted,
        label: (plan) =>
            plan.trialPeriod == null ? l.premiumSubscribe : l.premiumTryFree,
      ),
      TextButton(
        onPressed: _store.busy ? null : _store.restore,
        child: Text(l.premiumRestore),
      ),
    ];
  }

  /// Чего не хватает в действующем тарифе и на какой его можно сменить.
  List<Widget> _changePlan(
    BuildContext context,
    SubscriptionEntity status,
    TextStyle muted,
  ) {
    final l = context.l10n;
    final feature = widget.feature;
    final lacking = feature != null && !status.allows(feature);
    // Выданный вручную Premium меняем, только если он чего-то не даёт.
    final canChange =
        !status.shared &&
        !status.hasPaymentProblem &&
        status.plan != null &&
        (status.isFromGooglePlay || lacking);
    final plans = canChange && _store.billing != null
        ? _store.plans
              .where((p) => p.details != null && p.details!.code != status.plan)
              .toList()
        : const <PremiumPlan>[];
    return [
      if (lacking && status.premium) ...[
        const SizedBox(height: PoraSpacing.lg),
        Text(
          l.premiumNotInPlan(switch (feature) {
            PremiumFeature.weekMenu => l.premiumFeatureWeekMenu,
            PremiumFeature.insights => l.insightsTitle,
          }),
          style: PoraText.body,
        ),
      ],
      if (plans.isNotEmpty) ...[
        const SizedBox(height: PoraSpacing.xl),
        SectionLabel(l.premiumChangePlan),
        ..._choice(plans, muted, label: (_) => l.premiumChangePlan),
        if (status.isFromGooglePlay) ...[
          const SizedBox(height: PoraSpacing.sm),
          Text(
            l.premiumChangePlanHint,
            style: muted,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    ];
  }

  /// Подпись функции и тарифы, в которых она есть, если она есть не во всех.
  String _withPlans(String text, PremiumFeature feature) {
    final details = _store.plans.map((p) => p.details).nonNulls.toList();
    final names = [
      for (final d in details)
        if (d.includes(feature)) d.name,
    ];
    return names.isEmpty || names.length == details.length
        ? text
        : '$text\n${context.l10n.premiumOnlyInPlans(names.join(', '))}';
  }

  /// Выбор тарифа. Заранее отмечен самый дешёвый из тех, где есть всё.
  List<Widget> _choice(
    List<PremiumPlan> plans,
    TextStyle muted, {
    required String Function(PremiumPlan) label,
  }) {
    final l = context.l10n;
    final plan =
        plans.where((p) => p.id == _selectedId).firstOrNull ??
        plans.where((p) => p.isPopular).firstOrNull ??
        plans.where((p) => p.includesEverything).firstOrNull ??
        plans.first;
    final price = '${plan.price} / ${periodText(l, plan.period)}';
    return [
      for (final p in plans) ...[
        PlanTile(
          plan: p,
          selected: p.id == plan.id,
          popular: p.isPopular,
          onTap: () => setState(() => _selectedId = p.id),
        ),
        const SizedBox(height: PoraSpacing.sm),
      ],
      const SizedBox(height: PoraSpacing.sm),
      PoraPrimaryButton(
        label: label(plan),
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
    ];
  }
}
