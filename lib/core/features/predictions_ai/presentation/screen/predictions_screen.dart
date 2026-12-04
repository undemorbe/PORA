import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/add_item/domain/add_item_defaults.dart';
import 'package:pora/core/features/insights/domain/entity/popular_product.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/lists/presentation/widgets/list_picker_sheet.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/ai_tip_of_day_card.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/pora_chat_sheet.dart';
import 'package:pora/core/features/predictions_ai/presentation/widgets/soon_products.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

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

  @override
  void initState() {
    super.initState();
    _store.loadAll();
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
    if (active && !_wasActive) _store.loadAll();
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
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          // Жест пользователя — минуя throttle.
          onRefresh: () => _store.loadAll(force: true),
          child: Observer(
            builder: (_) => ListView(
              padding: const EdgeInsets.fromLTRB(
                PoraSpacing.lg,
                PoraSpacing.sm,
                PoraSpacing.lg,
                PoraSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.predictionsSectionSoon,
                        style: PoraText.display,
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          context.router.push(const InsightsRoute()),
                      tooltip: l.insightsTitle,
                      icon: const Icon(PhosphorIconsRegular.chartBar),
                    ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.lg),
                SoonProducts(
                  products: _soonProducts,
                  isLoading: _store.isPopularLoading,
                  errorMessage: _store.popularError,
                  onDismiss: _dismiss,
                  onAdd: _addToList,
                ),
                const SizedBox(height: PoraSpacing.lg),
                const AiTipOfDayCard(),
                const SizedBox(height: PoraSpacing.lg),
                FilledButton(
                  onPressed: () => openPoraChatSheet(context),
                  child: Text(l.aiCtaTitle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<PopularProductEntity> get _soonProducts {
    final products =
        _store.popularProducts
            .where((product) => !_dismissed.contains(product.name))
            .where((product) => product.currentDay > 0)
            .toList()
          ..sort((a, b) => b.currentDay.compareTo(a.currentDay));
    if (products.isEmpty) {
      return _store.popularProducts
          .where((product) => !_dismissed.contains(product.name))
          .take(3)
          .toList();
    }
    return products.take(3).toList();
  }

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
    res.fold((f) => PoraSnackbar.show(context, message: f.message), (_) {
      PoraSnackbar.show(context, message: context.l10n.predictionsAdded);
      _dismiss(product.name);
    });
  }
}
