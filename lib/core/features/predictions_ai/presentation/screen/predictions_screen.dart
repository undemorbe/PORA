import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/insights/domain/entity/popular_product.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart';
import 'package:pora/core/features/insights/presentation/widgets/insights_entry_card.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_picker_sheet.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/hint_tour_runner.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/widgets/under_bar_inset.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/ai_tip_of_day_card.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_sheet.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/soon_products.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';

@RoutePage()
class PredictionsPage extends StatefulWidget {
  const PredictionsPage({super.key});

  @override
  State<PredictionsPage> createState() => _PredictionsPageState();
}

class _PredictionsPageState extends State<PredictionsPage> {
  final StatisticsStore _store = GetIt.I<StatisticsStore>();
  final Set<String> _dismissed = <String>{};
  TabsRouter? _tabs;
  bool _wasActive = true;
  final _soonKey = GlobalKey();
  final _insightsKey = GlobalKey();
  final _chatKey = GlobalKey();
  final _menuKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  /// Подсказки — один раз и после загрузки: от неё зависит, где что стоит.
  Future<void> _load() async {
    await _store.loadAll();
    await WidgetsBinding.instance.endOfFrame;
    _showHints();
  }

  void _showHints() {
    final tabs = _tabs;
    if (!mounted ||
        (tabs != null && tabs.current.name != PredictionsRoute.name)) {
      return;
    }
    final l = context.l10n;
    unawaited(
      runHintTour(context, HintTour.pora, [
        CoachMarkStep(
          target: _soonKey,
          title: l.hintPoraSoonTitle,
          body: l.hintPoraSoonBody,
        ),
        CoachMarkStep(
          target: _insightsKey,
          title: l.hintPoraInsightsTitle,
          body: l.hintPoraInsightsBody,
        ),
        CoachMarkStep(
          target: _chatKey,
          title: l.hintPoraChatTitle,
          body: l.hintPoraChatBody,
        ),
        CoachMarkStep(
          target: _menuKey,
          title: l.hintPoraMenuTitle,
          body: l.hintPoraMenuBody,
        ),
      ]),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Вкладки AutoTabsScaffold живут постоянно — initState только на первом
    // показе. Обновляем данные на каждом возврате на вкладку (throttle и
    // «грязный» флаг после локальных изменений — внутри store).
    // Без AutoTabsRouter (вне shell'а) просто не подписываемся.
    final tabs = TabsRouterScope.of(context)?.controller;
    if (identical(tabs, _tabs)) return;
    _tabs?.removeListener(_onTabChanged);
    _tabs = tabs?..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    final active = _tabs?.current.name == PredictionsRoute.name;
    if (active && !_wasActive) unawaited(_load());
    _wasActive = active;
  }

  @override
  void dispose() {
    _tabs?.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: WinterFrame(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator.adaptive(
            // Жест пользователя — минуя throttle.
            onRefresh: () => _store.loadAll(force: true),
            child: Observer(
              builder: (_) => ListView(
                padding: EdgeInsets.fromLTRB(
                  PoraSpacing.lg,
                  PoraSpacing.sm,
                  PoraSpacing.lg,
                  PoraSpacing.xxl + underBarInset(context),
                ),
                children: [
                  Text(
                    l.predictionsSectionSoon,
                    key: _soonKey,
                    style: PoraText.display,
                  ),
                  const SizedBox(height: PoraSpacing.lg),
                  SoonProducts(
                    products: _soonProducts,
                    isLoading: _store.isPopularLoading,
                    failure: _store.popularError,
                    onRetry: _store.loadPopularProducts,
                    onDismiss: _dismiss,
                    onAdd: _addToList,
                  ),
                  const SizedBox(height: PoraSpacing.lg),
                  InsightsEntryCard(key: _insightsKey),
                  const SizedBox(height: PoraSpacing.lg),
                  const AiTipOfDayCard(),
                  const SizedBox(height: PoraSpacing.lg),
                  FilledButton(
                    key: _chatKey,
                    onPressed: () => openPoraChatSheet(context),
                    child: Text(l.aiCtaTitle),
                  ),
                  const SizedBox(height: PoraSpacing.md),
                  PoraOutlineButton(
                    key: _menuKey,
                    label: l.weekMenuTitle,
                    onPressed: () => context.router.push(const WeekMenuRoute()),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<PopularProductEntity> get _soonProducts => _store.dueSoon
      .where((product) => !_dismissed.contains(product.name))
      .take(3)
      .toList();

  void _dismiss(String name) {
    setState(() => _dismissed.add(name));
  }

  /// «＋ В список»: выбор списка → добавление товара с дефолтами.
  Future<void> _addToList(PopularProductEntity product) async {
    if (!await ConnectivityGuard.checkWrite(context)) return;
    if (!mounted) return;
    final lid = await showListPickerSheet(context);
    if (lid == null || !mounted) return;

    final res = await GetIt.I<AddItemUseCase>().call(
      listId: lid,
      name: product.name,
      section: AddItemDefaults.defaultSection,
      quantity: 1,
      unit: AddItemDefaults.defaultUnit,
      priority: 1,
      urgent: false,
      remindEveryDays: null,
    );
    if (!mounted) return;
    res.fold(
      (f) => PoraSnackbar.failure(
        context,
        f,
        title: context.l10n.quickAddFailed,
        onRetry: () => _addToList(product),
      ),
      (_) {
        PoraSnackbar.show(
          context,
          message: context.l10n.predictionsAdded,
          type: PoraSnackType.success,
        );
        _dismiss(product.name);
      },
    );
  }
}
