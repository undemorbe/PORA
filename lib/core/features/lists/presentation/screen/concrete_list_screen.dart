import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/features/families/domain/entity/member.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/groups/presentation/widgets/rename_list_sheet.dart';
import 'package:pora/core/features/item_sets/domain/item_set.dart';
import 'package:pora/core/features/item_sets/presentation/item_sets_sheet.dart';
import 'package:pora/core/features/lists/data/prefs/last_list_prefs.dart';
import 'package:pora/core/features/lists/domain/entity/products/product.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/features/lists/presentation/store/lists_store.dart';
import 'package:pora/core/features/lists/presentation/widgets/call_family_button.dart';
import 'package:pora/core/features/lists/presentation/widgets/product_tile.dart';
import 'package:pora/core/features/lists/presentation/widgets/quick_add_bar.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/network/websocket/app_websocket.dart';
import 'package:pora/core/internal/network/websocket/debouncer.dart';
import 'package:pora/core/internal/network/websocket/model/ws_data_model.dart';
import 'package:pora/core/internal/offline/outbox_replayer.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';
import 'package:pora/core/internal/widgets/offline_note.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/hint_tour_runner.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';
import 'package:pora/core/internal/widgets/pora_menu.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/responsive.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';

/// Экран списка: плитки товаров, строка добавления, кнопка «В магазин».
///
/// `listId` — единственный обязательный аргумент. Остальное при открытии по
/// ссылке или из уведомления берётся из ответа сервера и [GroupsStore].
@RoutePage()
class ListPage extends StatefulWidget {
  const ListPage({
    super.key,
    required this.listId,
    this.listName,
    this.members,
    this.ownerId,
    this.entry,
  });

  final String listId;
  final String? listName;
  final List<MemberEntity>? members;
  final String? ownerId;

  /// Быстрое действие, которым открыли список.
  final ListEntry? entry;

  @override
  State<ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<ListPage> {
  late final ListStore listStore;
  bool _searchOpen = false;
  StreamSubscription<WsDataModel>? _wsSub;
  final _debouncer = Debouncer();
  StreamSubscription<FlushOutcome>? _syncSub;
  StreamSubscription<String>? _boughtSub;
  ReactionDisposer? _queuedReaction;

  //! Цели подсказок
  final _addBarKey = GlobalKey();
  final _recipeKey = GlobalKey();
  final _firstTileKey = GlobalKey();
  final _shopKey = GlobalKey();
  final _moreKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    listStore = ListStore();
    listStore.getConcreteList(lid: widget.listId).then((_) => _onFirstLoad());
    unawaited(GetIt.I<LastListPrefs>().set(widget.listId));
    AnalyticsService.instance.logListOpened(widget.listId);
    _wsSub = AppWebsocket.instance.events.listen((event) {
      if (event.lid != widget.listId) return;
      if (listStore.deferRefresh()) return;
      _debouncer.call(_refresh);
    });
    // Очередь доехала до сервера (или отклонена) — сверяемся с сервером.
    // WS-эхо тут ненадёжно: сокет может переподключиться позже flush.
    _syncSub = GetIt.I<OutboxReplayer>().events.listen((_) {
      listStore.clearQueuedFlag();
      _debouncer.call(_refresh);
    });
    // Отметили в виджете, уведомлении или на экране блокировки.
    _boughtSub = PendingBoughtQueue.instance.applied.listen(
      (_) => _debouncer.call(_refresh),
    );
    _queuedReaction = reaction<bool>((_) => listStore.lastWriteQueued, (
      queued,
    ) {
      if (queued && mounted) {
        PoraSnackbar.show(context, message: context.l10n.offlineSavedQueued);
      }
    });
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    _debouncer.cancel();
    _syncSub?.cancel();
    _boughtSub?.cancel();
    _queuedReaction?.call();
    super.dispose();
  }

  Future<void> _refresh() => listStore.getConcreteList(lid: widget.listId);

  void _onFirstLoad() {
    switch (widget.entry) {
      case null:
        _showHints();
      case ListEntry.shop:
        if (mounted && listStore.toBuy.isNotEmpty) _openShop();
      case ListEntry.add:
        break; // клавиатуру открыло само поле
    }
  }

  void _openShop() => context.router.push(ShopModeRoute(store: listStore));

  /// Подсказки — один раз, после первой загрузки списка.
  void _showHints() {
    if (!mounted || listStore.list == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = context.l10n;
      runHintTours(context, {
        HintTour.list: [
          CoachMarkStep(
            target: _addBarKey,
            title: l.hintListAddTitle,
            body: l.hintListAddBody,
          ),
          CoachMarkStep(
            target: _firstTileKey,
            title: l.hintListTileTitle,
            body: l.hintListTileBody,
          ),
          CoachMarkStep(
            target: _shopKey,
            title: l.hintListShopTitle,
            body: l.hintListShopBody,
          ),
          CoachMarkStep(
            target: _moreKey,
            title: l.hintListMoreTitle,
            body: l.hintListMoreBody,
          ),
        ],
        HintTour.recipe: [
          CoachMarkStep(
            target: _recipeKey,
            title: l.hintListRecipeTitle,
            body: l.hintListRecipeBody,
          ),
        ],
      });
    });
  }

  GroupEntity? get _group => GetIt.I<GroupsStore>().groups
      .where((g) => g.list.id == widget.listId)
      .firstOrNull;

  /// Семья списка — для приглашения. У личного списка её нет.
  String? get _familyId => _group?.familyId;

  /// Свежее название: список могли переименовать, пока он открыт.
  String get _name =>
      _group?.list.name ?? listStore.list?.name ?? widget.listName ?? '';

  /// Есть ли в семье списка кто-то, кроме пользователя.
  bool get _canCallFamily => GetIt.I<GroupsStore>().groups.any(
    (g) =>
        g.list.id == widget.listId &&
        g.familyId != null &&
        g.members.length > 1,
  );

  List<MemberEntity> get _members => widget.members?.isNotEmpty == true
      ? widget.members!
      : listStore.derivedMembers;

  Future<void> _toggle(ProductEntity p) async {
    AppFeedback.instance.play(
      p.checked ? FeedbackCue.uncheck : FeedbackCue.check,
    );
    final ok = await listStore.toggleItemBought(itemId: p.id);
    if (!ok && mounted) {
      PoraSnackbar.failure(
        context,
        listStore.failure ?? const UnexpectedFailure('list change failed'),
        title: context.l10n.changeFailed,
      );
    }
  }

  Future<void> _edit(ProductEntity p) async {
    await context.router.push(
      ItemDetailRoute(itemId: p.id, listId: widget.listId),
    );
    if (mounted) await _refresh();
  }

  Future<String> _add(String input) async {
    if (!await ConnectivityGuard.checkWrite(context)) return input;
    final failed = await listStore.quickAdd(lid: widget.listId, input: input);
    if (failed.isEmpty) {
      AppFeedback.instance.play(FeedbackCue.add);
    } else if (mounted) {
      PoraSnackbar.failure(
        context,
        listStore.failure ?? const UnexpectedFailure('list change failed'),
        title: context.l10n.quickAddFailed,
      );
    }
    return failed.map((i) => i.source).join(', ');
  }

  void _closeSearch() {
    setState(() => _searchOpen = false);
    listStore.clearQuery();
  }

  /// В списке нет того, что искали, — добавляем и показываем весь список.
  Future<void> _addFromSearch() async {
    final rest = await _add(listStore.query.trim());
    if (rest.isEmpty && mounted) _closeSearch();
  }

  Future<void> _importRecipe() async {
    if (!await ensurePremium(context, source: 'recipe_import')) return;
    if (!mounted) return;
    await context.router.push(RecipeImportRoute(lid: widget.listId));
    // Импорт мог добавить часть товаров даже с ошибками.
    if (mounted) await _refresh();
  }

  Future<void> _addFromSet() =>
      showItemSetsSheet(context, listId: widget.listId, listStore: listStore);

  Future<void> _saveAsSet() => showItemSetEditor(
    context,
    familyId: _familyId,
    initial: ItemSetLine.fromProducts(listStore.items),
  );

  Future<void> _rename() async {
    final renamed = await showRenameListSheet(
      context,
      listId: widget.listId,
      name: _name,
    );
    if (renamed && mounted) await _refresh();
  }

  List<PoraMenuAction> _menuActions() {
    final l = context.l10n;
    final fid = _familyId;
    return [
      PoraMenuAction(
        icon: PhosphorIconsRegular.cookingPot,
        label: l.addFromRecipe,
        onTap: _importRecipe,
      ),
      PoraMenuAction(
        icon: PhosphorIconsRegular.stack,
        label: l.itemSetsAdd,
        onTap: _addFromSet,
      ),
      if (listStore.toBuy.isNotEmpty)
        PoraMenuAction(
          icon: PhosphorIconsRegular.floppyDisk,
          label: l.itemSetsSave,
          onTap: _saveAsSet,
        ),
      PoraMenuAction(
        icon: PhosphorIconsRegular.pencilSimple,
        label: l.renameList,
        onTap: _rename,
      ),
      if (_members.isNotEmpty)
        PoraMenuAction(
          icon: PhosphorIconsRegular.users,
          label: l.membersScreenTitle,
          onTap: () => context.router.push(
            MembersRoute(members: _members, ownerId: widget.ownerId),
          ),
        ),
      if (fid != null)
        PoraMenuAction(
          icon: PhosphorIconsRegular.userPlus,
          label: l.settingsInvitePill,
          onTap: () => context.router.push(InviteRoute(familyId: fid)),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_searchOpen,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _closeSearch();
      },
      child: Scaffold(
        body: WinterFrame(
          child: SafeArea(
            child: AdaptiveContainer(
              child: Column(
                children: [
                  _searchOpen ? _searchBar(context) : _topBar(context),
                  Expanded(
                    child: RefreshIndicator.adaptive(
                      onRefresh: _refresh,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: PoraSpacing.lg,
                            ),
                            sliver: SliverToBoxAdapter(
                              child: Column(
                                children: [
                                  if (!_searchOpen) _header(context),
                                  const OfflineNote(),
                                ],
                              ),
                            ),
                          ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(
                              PoraSpacing.lg,
                              0,
                              PoraSpacing.lg,
                              PoraSpacing.lg,
                            ),
                            sliver: Observer(builder: _tiles),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Не в body: иначе снекбар закрывает поле ввода.
        bottomNavigationBar: _searchOpen
            ? null
            : Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SafeArea(
                  top: false,
                  child: Center(
                    heightFactor: 1,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: contentMaxWidthFor(context.screenWidth),
                      ),
                      child: _addPanel(context),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PoraSpacing.xs),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.router.maybePop(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(PhosphorIconsRegular.caretLeft, size: 26),
          ),
          const Spacer(),
          Row(
            key: _moreKey,
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => setState(() => _searchOpen = true),
                tooltip: context.l10n.search,
                icon: const Icon(PhosphorIconsRegular.magnifyingGlass),
              ),
              PoraMenuButton(actions: _menuActions),
            ],
          ),
        ],
      ),
    );
  }

  Widget _searchBar(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        PoraSpacing.lg,
        PoraSpacing.xs,
        PoraSpacing.lg,
        PoraSpacing.md,
      ),
      child: TextField(
        autofocus: true,
        onChanged: listStore.setQuery,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l.searchHint,
          prefixIcon: const Icon(PhosphorIconsRegular.magnifyingGlass),
          suffixIcon: IconButton(
            onPressed: _closeSearch,
            tooltip: l.cancel,
            icon: const Icon(PhosphorIconsRegular.x),
          ),
        ),
      ),
    );
  }

  /// Рецепт — рядом с полем ввода: это тоже способ добавить товары.
  Widget _addPanel(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PoraSpacing.lg),
          child: TextButton.icon(
            key: _recipeKey,
            onPressed: _importRecipe,
            style: TextButton.styleFrom(
              backgroundColor: context.colors.primaryTint,
              foregroundColor: context.colors.primaryDark,
              padding: const EdgeInsets.symmetric(horizontal: PoraSpacing.md),
              minimumSize: const Size(0, 40),
            ),
            icon: const Icon(PhosphorIconsBold.cookingPot, size: 20),
            label: Text(context.l10n.addFromRecipe),
          ),
        ),
        QuickAddBar(
          key: _addBarKey,
          onSubmit: _add,
          autofocus: widget.entry == ListEntry.add,
        ),
      ],
    );
  }

  Widget _header(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: PoraSpacing.lg),
      child: Observer(
        builder: (context) {
          final left = listStore.toBuy.length;
          final hasItems = listStore.list?.sections.isNotEmpty ?? false;
          final title = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _name,
                style: PoraText.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasItems)
                Text(
                  left == 0 ? l.allBought : l.itemsLeft(left),
                  style: PoraText.subtitle.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
            ],
          );
          final shop = ElevatedButton.icon(
            key: _shopKey,
            onPressed: _openShop,
            style: ElevatedButton.styleFrom(
              backgroundColor: PoraShopColors.bg,
              foregroundColor: PoraShopColors.text,
              minimumSize: const Size(0, 48),
            ),
            icon: const Icon(PhosphorIconsBold.shoppingCart, size: 20),
            label: Text(l.shopMode),
          );
          // Крупный системный шрифт — кнопке нет места рядом с названием.
          final large = MediaQuery.textScalerOf(context).scale(1) > 1.25;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (large) ...[
                title,
                if (left > 0) ...[const SizedBox(height: PoraSpacing.sm), shop],
              ] else
                Row(
                  children: [
                    Expanded(child: title),
                    if (left > 0) ...[
                      const SizedBox(width: PoraSpacing.md),
                      shop,
                    ],
                  ],
                ),
              if (_canCallFamily) ...[
                const SizedBox(height: PoraSpacing.sm),
                CallFamilyButton(listId: widget.listId),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _tiles(BuildContext context) {
    final l = context.l10n;
    final tiles = listStore.tiles;
    if (tiles.isEmpty) {
      final Widget child;
      if (listStore.isLoading && listStore.list == null) {
        child = const Padding(padding: EdgeInsets.all(56), child: PoraLoader());
      } else if (listStore.list == null) {
        child = PoraFailureMessage(
          listStore.failure ?? const UnexpectedFailure('list is missing'),
          title: l.errorDuringLoading,
          onRetry: _refresh,
        );
      } else if (listStore.query.trim().isNotEmpty) {
        child = PoraMessage(
          clip: PoraClip.search,
          title: l.searchNothingFound,
          actionLabel: l.searchAddItem(listStore.query.trim()),
          onAction: _addFromSearch,
        );
      } else {
        child = PoraMessage(
          clip: PoraClip.empty,
          title: l.listNoProductsTitle,
          subtitle: l.listNoProductsSubtitle,
        );
      }
      return SliverToBoxAdapter(child: child);
    }
    // Крупный системный шрифт — плитка растёт вместе с подписью.
    final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
    return SoftSliver(
      key: const ValueKey('tiles'),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 150,
          mainAxisExtent: 100 + 60 * scale,
          mainAxisSpacing: PoraSpacing.sm,
          crossAxisSpacing: PoraSpacing.sm,
        ),
        itemCount: tiles.length,
        itemBuilder: (_, i) {
          final p = tiles[i];
          final tile = ProductTile(
            key: ValueKey(p.id),
            product: p,
            onToggle: () => _toggle(p),
            onEdit: () => _edit(p),
          );
          return i == 0 ? KeyedSubtree(key: _firstTileKey, child: tile) : tile;
        },
      ),
    );
  }
}
