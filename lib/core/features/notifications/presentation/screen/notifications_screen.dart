import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/notifications/domain/entity/notification_entity.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/notifications/presentation/store/notifications_store.dart';
import 'package:pora/core/features/notifications/presentation/widgets/notification_tile.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';

/// Уведомления по дням; смахнуть — удалить, остальное в «…». Live-стрим приходит по FCM в foreground.
@RoutePage()
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // Shared store — bell на groups и эта страница видят один state.
  final NotificationsStore store = GetIt.I<NotificationsStore>();

  @override
  void initState() {
    super.initState();
    store.load();
  }

  // dispose не нужен — store общий, живёт всё приложение.

  Future<void> _confirmClearAll() async {
    final ok = await showAdaptiveDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(context.l10n.notificationsClearAll),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.l10n.notificationsDelete,
              style: TextStyle(color: context.colors.danger),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await store.clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator.adaptive(
          onRefresh: store.load,
          child: Observer(
            builder: (context) {
              return CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      PoraSpacing.screen,
                      6,
                      PoraSpacing.screen,
                      PoraSpacing.md,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: ScreenBackHeader(
                        title: l.notificationsTitle,
                        trailing: store.items.isEmpty
                            ? null
                            : PopupMenuButton<Future<void> Function()>(
                                icon: const Icon(PhosphorIconsBold.dotsThree),
                                onSelected: (action) => action(),
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: store.markAllRead,
                                    enabled: store.unreadCount > 0,
                                    child: Text(l.notificationsReadAll),
                                  ),
                                  PopupMenuItem(
                                    value: _confirmClearAll,
                                    child: Text(l.notificationsClearAll),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: PoraSpacing.md),
                  ),
                  if (store.isLoading && store.items.isEmpty)
                    const SliverFillRemaining(child: PoraLoader())
                  else if (store.items.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: switch (store.failure) {
                        final failure? => PoraFailureMessage(
                          failure,
                          title: l.errorNotifications,
                          onRetry: store.load,
                        ),
                        null => PoraMessage(
                          clip: PoraClip.bell,
                          title: l.notificationsEmptyTitle,
                          subtitle: l.notificationsEmptyBody,
                        ),
                      },
                    )
                  else
                    _GroupedList(store: store),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.store});
  final NotificationsStore store;

  /// Тап: помечаем прочитанным и роутим по deeplink или payload (screen/list-id/item-id).
  Future<void> _open(NotificationEntity n) async {
    if (n.unread) await store.markRead(n.id);
    final link = n.effectiveDeeplink;
    if (link != null && link.isNotEmpty) {
      await DeepLinkHandler.instance.handleDeeplink(link);
      return;
    }
    if (n.data.isNotEmpty) {
      await DeepLinkHandler.instance.handle(Map<String, dynamic>.from(n.data));
    }
  }

  String _label(BuildContext ctx, DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return ctx.l10n.notificationsGroupToday;
    if (diff == 1) return ctx.l10n.notificationsGroupYesterday;
    final locale = Localizations.localeOf(ctx).toString();
    return DateFormat('d MMMM', locale).format(day);
  }

  @override
  Widget build(BuildContext context) {
    final groups = store.groupedByDay();
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (_, gIdx) {
        final g = groups[gIdx];
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            PoraSpacing.screen,
            PoraSpacing.sm,
            PoraSpacing.screen,
            PoraSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  _label(context, g.day),
                  style: PoraText.small.copyWith(
                    color: context.colors.textSubtle,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              PoraRowsCard(
                children: [
                  for (final n in g.items)
                    _SlidableRow(
                      key: ValueKey('notif-${n.id}'),
                      notif: n,
                      onTap: () => _open(n),
                      onDelete: () => store.delete(n.id),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlidableRow extends StatelessWidget {
  const _SlidableRow({
    super.key,
    required this.notif,
    required this.onTap,
    required this.onDelete,
  });

  final NotificationEntity notif;
  final VoidCallback? onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey('slide-${notif.id}'),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.28,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: context.colors.danger,
            foregroundColor: Colors.white,
            icon: PhosphorIconsRegular.trash,
            label: context.l10n.notificationsDelete,
          ),
        ],
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: NotificationTile(
          title: notif.title ?? '',
          body: notif.body ?? '',
          time: DateFormat.Hm().format(notif.receivedAt),
          unread: notif.unread,
          deeplink: notif.effectiveDeeplink,
          actionLabel: notif.actionLabel,
        ),
      ),
    );
  }
}
