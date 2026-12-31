import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/subscription/presentation/premium_gate.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/friends/presentation/widgets/friends_button.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/groups/presentation/widgets/create_group_sheet.dart';
import 'package:pora/core/features/groups/presentation/widgets/group_tile.dart';
import 'package:pora/core/features/groups/presentation/widgets/rename_list_sheet.dart';
import 'package:pora/core/features/groups/presentation/widgets/notif_bell.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/hint_tour_runner.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/network/websocket/app_websocket.dart';
import 'package:pora/core/internal/network/websocket/debouncer.dart';
import 'package:pora/core/internal/network/websocket/model/ws_data_model.dart';
import 'package:pora/core/internal/platform/pending_bought_queue.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/under_bar_inset.dart';
import 'package:pora/core/internal/widgets/deletion_dialogue.dart';
import 'package:pora/core/internal/widgets/offline_note.dart';
import 'package:pora/core/internal/widgets/pora_menu.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';
import 'package:pora/core/internal/widgets/responsive.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';
import 'package:pora/core/internal/widgets/winter/winter_season.dart';
import 'package:pora/core/internal/widgets/winter/winter_frame.dart';

/// Главный экран: все списки плитками. Группа = список.
@RoutePage()
class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  final GroupsStore store = GetIt.I<GroupsStore>();
  StreamSubscription<WsDataModel>? _sub;
  StreamSubscription<String>? _boughtSub;

  //! Счётчик друзей
  final _friends = GetIt.I<FriendsStore>();
  StreamSubscription<NotificationEntity>? _pushSub;
  late final AppLifecycleListener _lifecycle;
  final _debouncer = Debouncer();

  //! Цели подсказок
  final _newListKey = GlobalKey();
  final _firstListKey = GlobalKey();
  final _bellKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Первый load уже запущен DI (`GroupsStore()..load()`) — повторный
    // вызов склеивается с ним и в сеть не идёт.
    store.load().then((_) => _showHints());
    _friends.load();
    // Заявку и приглашение приносит пуш; в фоне он прошёл мимо приложения.
    _pushSub = NotificationService.instance.notifications$.listen(
      (_) => _friends.load(),
    );
    _lifecycle = AppLifecycleListener(onResume: _friends.load);
    _sub = AppWebsocket.instance.events.listen(_onWsEvent);
    // Отметка из виджета или уведомления: по личным спискам WS молчит.
    _boughtSub = PendingBoughtQueue.instance.applied.listen((_) {
      _pendingFullReload = true;
      _debouncer.call(_flushWsEvents);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _boughtSub?.cancel();
    _pushSub?.cancel();
    _lifecycle.dispose();
    _debouncer.cancel();
    super.dispose();
  }

  /// Подсказки — один раз, когда списки уже на экране.
  void _showHints() {
    if (!mounted || store.failure != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !context.routeData.isActive) return;
      final l = context.l10n;
      runHintTour(context, HintTour.home, [
        CoachMarkStep(
          target: _firstListKey,
          title: l.hintHomeListTitle,
          body: l.hintHomeListBody,
        ),
        CoachMarkStep(
          target: _newListKey,
          title: l.hintHomeNewListTitle,
          body: l.hintHomeNewListBody,
        ),
        CoachMarkStep(
          target: _bellKey,
          title: l.hintHomeBellTitle,
          body: l.hintHomeBellBody,
        ),
      ]);
    });
  }

  /// Семьи, затронутые WS-событиями за окно debounce.
  final _pendingFamilies = <String>{};
  bool _pendingFullReload = false;

  void _onWsEvent(WsDataModel e) {
    final fid = e.fid;
    if (fid != null && e.lid != null) {
      // Изменился список/товар — достаточно lists одной семьи.
      _pendingFamilies.add(fid);
    } else {
      // Событие уровня семьи (участники, удаление) или без fid — полный refresh.
      _pendingFullReload = true;
    }
    _debouncer.call(_flushWsEvents);
  }

  void _flushWsEvents() {
    if (_pendingFullReload) {
      store.load();
    } else {
      for (final fid in _pendingFamilies) {
        store.refreshFamily(fid);
      }
    }
    _pendingFamilies.clear();
    _pendingFullReload = false;
  }

  Future<void> _open(GroupEntity g, {ListEntry? entry}) async {
    await context.router.push(
      ListRoute(
        listId: g.list.id,
        listName: g.list.name,
        members: g.members,
        ownerId: g.ownerId,
        entry: entry,
      ),
    );
    // Счётчики личных списков не приходят по WS — сверяемся после возврата.
    if (mounted) unawaited(store.load());
  }

  Future<void> _importRecipe(GroupEntity g) async {
    if (!await ensurePremium(context, source: 'recipe_import')) return;
    if (!mounted) return;
    await context.router.push(RecipeImportRoute(lid: g.list.id));
    if (mounted) unawaited(store.load());
  }

  /// Новый список сразу открываем: его создают, чтобы вписать товары.
  Future<void> _create() async {
    final id = await showCreateGroupSheet(context, store: store);
    final group = store.groups.where((g) => g.list.id == id).firstOrNull;
    if (group != null && mounted) await _open(group);
  }

  /// Подтверждение → действие стора → снекбар при ошибке. 403 с
  /// [forbiddenMessage] — сервер не считает пользователя владельцем.
  Future<void> _confirmGroupAction(
    BuildContext context, {
    required String title,
    required String actionLabel,
    required Future<Failure?> Function() action,
    required String failedMessage,
    String? forbiddenMessage,
  }) async {
    if (!await ConnectivityGuard.checkWrite(context)) return;
    if (!context.mounted) return;
    await showAdaptiveDialog(
      context: context,
      builder: (context) => DeletionDialogue(
        title: title,
        actionLabel: actionLabel,
        onDelete: () async {
          final failure = await action();
          if (failure == null) AppFeedback.instance.play(FeedbackCue.remove);
          if (failure == null || !mounted) return;
          final forbidden = failure is ApiFailure && failure.statusCode == 403;
          if (forbidden && forbiddenMessage != null) {
            PoraSnackbar.show(
              this.context,
              message: forbiddenMessage,
              type: PoraSnackType.failure,
            );
          } else {
            PoraSnackbar.failure(this.context, failure, title: failedMessage);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: WinterFrame(
        child: SafeArea(
          bottom: false,
          child: AdaptiveContainer(
            child: RefreshIndicator.adaptive(
              onRefresh: () => (store.load(), _friends.load()).wait,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      PoraSpacing.lg,
                      PoraSpacing.sm,
                      PoraSpacing.xs,
                      PoraSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(l.homeTitle, style: PoraText.display),
                          ),
                          FriendsButton(
                            onTap: () =>
                                context.router.push(const FriendsRoute()),
                          ),
                          NotifBell(
                            key: _bellKey,
                            onTap: () =>
                                context.router.push(const NotificationsRoute()),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: PoraSpacing.lg),
                    sliver: SliverToBoxAdapter(child: OfflineNote()),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      PoraSpacing.lg,
                      0,
                      PoraSpacing.lg,
                      PoraSpacing.xxl,
                    ),
                    sliver: Observer(builder: _grid),
                  ),
                  if (WinterSeason.isNow)
                    const SliverToBoxAdapter(child: _Party()),
                  SliverToBoxAdapter(
                    child: SizedBox(height: underBarInset(context)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _grid(BuildContext context) {
    final l = context.l10n;
    if (store.groups.isEmpty) {
      final Widget child;
      if (store.isLoading) {
        child = const Padding(padding: EdgeInsets.all(56), child: PoraLoader());
      } else if (store.failure case final failure?) {
        child = PoraFailureMessage(
          failure,
          title: l.loadFailed,
          onRetry: store.load,
        );
      } else {
        child = PoraMessage(
          key: _newListKey,
          clip: PoraClip.bag,
          title: l.listsEmptyTitle,
          actionLabel: l.newList,
          onAction: _create,
          secondaryLabel: l.haveInviteCode,
          onSecondary: () =>
              context.router.push(InvitationConnectRoute(linkCode: '')),
        );
      }
      return SliverToBoxAdapter(child: child);
    }

    final me = store.currentUserId;
    final groups = store.groups.toList();
    return SoftSliver(
      key: const ValueKey('lists'),
      sliver: SliverLayoutBuilder(
        builder: (context, box) {
          final columns = gridColumnsFor(box.crossAxisExtent).clamp(2, 4);
          const gap = PoraSpacing.md;
          final side = (box.crossAxisExtent - gap * (columns - 1)) / columns;
          // Под квадратом — две строки подписи, растут с системным шрифтом.
          final caption = MediaQuery.textScalerOf(context).scale(42) + 14;
          return SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: side + caption,
              mainAxisSpacing: PoraSpacing.lg,
              crossAxisSpacing: gap,
            ),
            itemCount: groups.length + 1,
            itemBuilder: (context, i) => switch (i) {
              _ when i == groups.length => NewListTile(
                key: _newListKey,
                onTap: _create,
              ),
              0 => KeyedSubtree(
                key: _firstListKey,
                child: _tile(context, groups[i], me),
              ),
              _ => _tile(context, groups[i], me),
            },
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, GroupEntity g, String? me) {
    final l = context.l10n;
    final fid = g.familyId;
    final hasToBuy = g.list.sections.any((s) => s.items.any((p) => !p.checked));
    return GroupTile(
      key: ValueKey(g.list.id),
      group: g,
      onOpen: () => _open(g),
      actions: [
        PoraMenuAction(
          icon: PhosphorIconsRegular.plus,
          label: l.listAdd,
          onTap: () => _open(g, entry: ListEntry.add),
        ),
        if (hasToBuy)
          PoraMenuAction(
            icon: PhosphorIconsRegular.shoppingCart,
            label: l.shopMode,
            onTap: () => _open(g, entry: ListEntry.shop),
          ),
        PoraMenuAction(
          icon: PhosphorIconsRegular.cookingPot,
          label: l.addFromRecipe,
          onTap: () => _importRecipe(g),
        ),
        PoraMenuAction(
          icon: PhosphorIconsRegular.pencilSimple,
          label: l.renameList,
          onTap: () => showRenameListSheet(
            context,
            listId: g.list.id,
            name: g.list.name,
          ),
        ),
        if (g.members.isNotEmpty)
          PoraMenuAction(
            icon: PhosphorIconsRegular.users,
            label: l.membersScreenTitle,
            onTap: () => context.router.push(
              MembersRoute(members: g.members, ownerId: g.ownerId),
            ),
          ),
        if (fid != null)
          PoraMenuAction(
            icon: PhosphorIconsRegular.userPlus,
            label: l.settingsInvitePill,
            onTap: () => context.router.push(InviteRoute(familyId: fid)),
          ),
        if (g.canLeave(me))
          PoraMenuAction(
            icon: PhosphorIconsRegular.signOut,
            label: l.leaveList,
            danger: true,
            onTap: () => _confirmGroupAction(
              context,
              title: l.groupLeaveTitle,
              actionLabel: l.leaveList,
              action: () => store.leaveGroup(g),
              failedMessage: l.groupLeaveFailed,
            ),
          ),
        if (g.canDelete(me))
          PoraMenuAction(
            icon: PhosphorIconsRegular.trash,
            label: l.deleteList,
            danger: true,
            onTap: () => _confirmGroupAction(
              context,
              title: l.groupDeletionTitle,
              actionLabel: l.deleteList,
              action: () => store.deleteGroup(g),
              failedMessage: l.groupDeleteFailed,
              forbiddenMessage: l.groupDeleteOwnerOnly,
            ),
          ),
      ],
    );
  }
}

/// Праздничная картинка под списками.
class _Party extends StatelessWidget {
  const _Party();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: PoraSpacing.xxl),
    child: Center(
      child: Image.asset(
        'assets/winter/party.webp',
        width: 220,
        cacheWidth: 660,
        excludeFromSemantics: true,
      ),
    ),
  );
}
