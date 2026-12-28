import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mobx/mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/catalog/presentation/product_art.dart';
import 'package:pora/core/features/catalog/presentation/product_kinds.dart';
import 'package:pora/core/features/lists/domain/added_items.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/shop_queue.dart';
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/features/lists/presentation/widgets/product_swap.dart';
import 'package:pora/core/features/lists/presentation/widgets/product_tile.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/hint_tour_runner.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';
import 'package:pora/core/internal/app/app.dart';
import 'package:pora/core/internal/device/keep_screen_on.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

/// Режим «В магазине»: один товар на экране и одна большая кнопка.
/// Делит [ListStore] с экраном списка — тот под ним и держит обновления.
@RoutePage()
class ShopModePage extends StatefulWidget {
  const ShopModePage({super.key, required this.store});

  final ListStore store;

  @override
  State<ShopModePage> createState() => _ShopModePageState();
}

class _ShopModePageState extends State<ShopModePage> {
  final _queue = ShopQueue();
  final _takeKey = GlobalKey();
  final _laterKey = GlobalKey();

  /// Все товары похода, включая уже взятые.
  final _tripIds = <String>{};
  ProductEntity? _lastTaken;
  late final AddedItems _added;
  late final ReactionDisposer _addedReaction;

  @override
  void initState() {
    super.initState();
    unawaited(KeepScreenOn.set(true));
    _added = AddedItems(widget.store.items);
    _addedReaction = reaction((_) => widget.store.items.toList(), (items) {
      setState(() => _added.update(items));
      _syncTrip();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncTrip();
      _showHints();
    });
  }

  /// Подсказки — один раз и только когда есть что покупать.
  void _showHints() {
    final left = widget.store.toBuy.length;
    if (!mounted || left == 0) return;
    final l = context.l10n;
    unawaited(
      runHintTour(context, HintTour.shop, [
        CoachMarkStep(
          target: _takeKey,
          title: l.hintShopTakeTitle,
          body: l.hintShopTakeBody,
        ),
        // На последнем товаре кнопка «Позже» скрыта.
        if (left > 1)
          CoachMarkStep(
            target: _laterKey,
            title: l.hintShopLaterTitle,
            body: l.hintShopLaterBody,
          ),
      ]),
    );
  }

  /// Тот же поход — на экране блокировки (Live Activity / Live Update).
  void _syncTrip() {
    final list = widget.store.list;
    if (!mounted || list == null) return;
    final l = context.l10n;
    final order = _queue.order(widget.store.toBuy);
    _tripIds.addAll(order.map((p) => p.id));
    unawaited(
      ShoppingTripService.instance.show(
        ShoppingTrip(
          listId: list.id,
          listName: list.name,
          total: _tripIds.length,
          left: order.length,
          items: [
            for (final p in order)
              TripItem(
                id: p.id,
                name: p.name,
                amount: amountLabel(context, p) ?? '',
              ),
          ],
          labels: TripLabels(
            take: l.shopTaken,
            next: l.tripNext,
            done: l.allBought,
            channel: l.tripChannel,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(KeepScreenOn.set(false));
    _addedReaction();
    unawaited(ShoppingTripService.instance.end());
    super.dispose();
  }

  void _postpone(ProductEntity p) {
    setState(() {
      _added.clear();
      _queue.postpone(p.id);
    });
    _syncTrip();
  }

  Future<void> _take(ProductEntity p) async {
    final last = widget.store.toBuy.length == 1;
    AppFeedback.instance.play(last ? FeedbackCue.success : FeedbackCue.check);
    setState(() {
      _lastTaken = p;
      _added.clear();
    });
    if (await widget.store.toggleItemBought(itemId: p.id) || !mounted) return;
    if (_lastTaken?.id == p.id) setState(() => _lastTaken = null);
    _showFailure();
  }

  Future<void> _undo(ProductEntity p) async {
    AppFeedback.instance.play(FeedbackCue.uncheck);
    setState(() => _lastTaken = null);
    if (await widget.store.toggleItemBought(itemId: p.id) || !mounted) return;
    _showFailure();
  }

  void _showFailure() => PoraSnackbar.failure(
    context,
    widget.store.failure ?? const UnexpectedFailure('list change failed'),
    title: context.l10n.changeFailed,
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle(Brightness.dark),
      child: Scaffold(
        backgroundColor: PoraShopColors.bg,
        body: SafeArea(
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: PoraShopColors.text),
            child: Padding(
              padding: const EdgeInsets.all(PoraSpacing.lg),
              child: Observer(
                builder: (context) {
                  final order = _queue.order(widget.store.toBuy);
                  final current = order.firstOrNull;
                  final next = order.length > 1 ? order[1] : null;
                  final taken = _lastTaken;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              current == null ? '' : l.itemsLeft(order.length),
                              style: PoraText.heading,
                            ),
                          ),
                          IconButton(
                            onPressed: () => context.router.maybePop(),
                            tooltip: l.shopBack,
                            color: PoraShopColors.text,
                            iconSize: 28,
                            icon: const Icon(PhosphorIconsBold.x),
                          ),
                        ],
                      ),
                      if (_added.names.isNotEmpty)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            l.shopAdded(_added.names.join(', ')),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: PoraText.subtitle.copyWith(
                              color: PoraShopColors.action,
                            ),
                          ),
                        ),
                      Expanded(
                        child: current == null
                            ? _Done(title: l.allBought)
                            : _Current(product: current),
                      ),
                      if (taken != null)
                        TextButton(
                          onPressed: () => _undo(taken),
                          style: TextButton.styleFrom(
                            foregroundColor: PoraShopColors.text,
                            minimumSize: const Size.fromHeight(48),
                          ),
                          child: Text(
                            l.shopUndo(taken.name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      const SizedBox(height: PoraSpacing.sm),
                      _ShopButton(
                        key: _takeKey,
                        label: current == null ? l.shopBack : l.shopTaken,
                        onPressed: current == null
                            ? () => context.router.maybePop()
                            : () => _take(current),
                      ),
                      const SizedBox(height: PoraSpacing.sm),
                      // Место держим всегда: иначе на последнем товаре под
                      // палец вместо «Взято» приезжает «Вернуть».
                      Visibility.maintain(
                        visible: next != null,
                        child: _ShopButton(
                          key: _laterKey,
                          label: l.shopLater(next?.name ?? ''),
                          primary: false,
                          onPressed: current == null || next == null
                              ? null
                              : () => _postpone(current),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Current extends StatelessWidget {
  const _Current({required this.product});

  final ProductEntity product;

  @override
  Widget build(BuildContext context) {
    final amount = amountLabel(context, product);
    return Center(
      child: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          child: Column(
            children: [
              ProductSwap(
                id: product.id,
                child: ProductKinds(
                  names: [product.name],
                  builder: (_, kinds) => ProductArt(kinds.single, size: 168),
                ),
              ),
              const SizedBox(height: PoraSpacing.xl),
              Text(
                product.name,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: PoraText.display.copyWith(fontSize: 42, height: 1.05),
              ),
              if (amount != null) ...[
                const SizedBox(height: PoraSpacing.sm),
                Text(
                  amount,
                  style: PoraText.title.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
              if (product.urgent) ...[
                const SizedBox(height: PoraSpacing.sm),
                Text(
                  context.l10n.listUrgent,
                  style: PoraText.heading.copyWith(
                    color: PoraShopColors.action,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const PoraMotion(PoraClip.done, size: 260),
        const SizedBox(height: PoraSpacing.xl),
        Text(
          title,
          textAlign: TextAlign.center,
          style: PoraText.display.copyWith(fontSize: 42, height: 1.05),
        ),
      ],
    );
  }
}

class _ShopButton extends StatelessWidget {
  const _ShopButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: primary
            ? PoraShopColors.action
            : PoraShopColors.bgDark,
        foregroundColor: primary
            ? PoraShopColors.onAction
            : PoraShopColors.text,
        minimumSize: Size.fromHeight(primary ? 76 : 52),
        shape: const StadiumBorder(),
        textStyle: primary ? PoraText.title : PoraText.button,
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    return PressBounce(enabled: onPressed != null, child: button);
  }
}
