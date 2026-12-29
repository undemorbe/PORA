import 'package:auto_route/auto_route.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/friends/data/friends_remote.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/domain/friend_activity.dart';
import 'package:pora/core/features/friends/presentation/friend_actions.dart';
import 'package:pora/core/features/friends/presentation/store/friend_activity_store.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/friends/presentation/widgets/invite_friends.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/insights/presentation/store/statistics_store.dart'
    show insightsPeriods;
import 'package:pora/core/features/insights/presentation/widgets/activity_chart.dart';
import 'package:pora/core/features/insights/presentation/widgets/metric_tiles.dart';
import 'package:pora/core/features/insights/presentation/widgets/period_switch.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_menu.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/responsive.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Как часто друг или участник общего списка добавляет и покупает.
@RoutePage()
class FriendActivityPage extends StatefulWidget {
  const FriendActivityPage({
    super.key,
    required this.userId,
    required this.name,
  });

  final String userId;
  final String name;

  @override
  State<FriendActivityPage> createState() => _FriendActivityPageState();
}

class _FriendActivityPageState extends State<FriendActivityPage> {
  final _friends = GetIt.I<FriendsStore>();
  late final _store = FriendActivityStore(
    remote: GetIt.I<FriendsRemote>(),
    userId: widget.userId,
  );

  @override
  void initState() {
    super.initState();
    _store.load();
    // Открыли из участников: друг ли это, ещё не знаем.
    if (_friends.overview == null) _friends.load();
  }

  Future<void> _addFriend() async {
    // Встречная заявка сразу даёт дружбу — а с ней и цифры по всем спискам.
    if (await FriendActions.addMember(context, widget.userId)) {
      await _store.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: AdaptiveContainer(
          child: RefreshIndicator.adaptive(
            onRefresh: _store.load,
            child: Observer(
              builder: (context) {
                final overview = _friends.overview;
                final friend = overview?.friend(widget.userId);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    PoraSpacing.screen,
                    PoraSpacing.sm,
                    PoraSpacing.screen,
                    PoraSpacing.xxl,
                  ),
                  children: [
                    ScreenBackHeader(
                      title: widget.name.isEmpty
                          ? l.friendsNoName
                          : widget.name,
                      trailing: friend == null
                          ? null
                          : PoraMenuButton(
                              actions: () => [
                                PoraMenuAction(
                                  icon: PhosphorIconsRegular.userMinus,
                                  label: l.friendsRemove,
                                  danger: true,
                                  onTap: () => FriendActions.remove(
                                    context,
                                    widget.userId,
                                    onRemoved: () =>
                                        this.context.router.maybePop(),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: PoraSpacing.lg),
                    if (overview != null) ..._relation(overview, friend),
                    PeriodSwitch(
                      periods: insightsPeriods,
                      value: _store.period,
                      onChanged: (days) {
                        if (days != _store.period) _store.setPeriod(days);
                      },
                    ),
                    const SizedBox(height: PoraSpacing.lg),
                    if (_store.activity case final activity?)
                      ..._activity(context, activity)
                    else if (_store.failure case final failure?)
                      _failed(failure)
                    else
                      const SizedBox(height: 220, child: PoraLoader()),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Одно главное действие с этим человеком.
  List<Widget> _relation(FriendsOverview overview, Friend? friend) {
    final l = context.l10n;
    final id = widget.userId;
    if (friend == null && id == GetIt.I<GroupsStore>().currentUserId) {
      return const [];
    }
    final Widget child;
    if (friend != null) {
      child = PoraPrimaryButton(
        icon: PhosphorIconsRegular.userPlus,
        label: l.friendsInvite,
        onPressed: () => showInviteToListSheet(context, friend.user),
      );
    } else if (overview.outgoing.any((r) => r.user.id == id)) {
      child = PoraOutlineButton(label: l.friendsWaitingTitle);
    } else if (overview.incoming.any((r) => r.user.id == id) ||
        overview.suggestions.any((u) => u.id == id)) {
      child = PoraPrimaryButton(
        icon: PhosphorIconsRegular.userPlus,
        label: l.friendsAddAsFriend,
        isLoading: _friends.busy.contains(id),
        onPressed: _addFriend,
      );
    } else {
      return const [];
    }
    return [child, const SizedBox(height: PoraSpacing.lg)];
  }

  Widget _failed(Failure failure) {
    final l = context.l10n;
    final closed =
        failure is ApiFailure && failure.code == ApiErrorCode.forbidden;
    return closed
        ? PoraMessage(
            clip: PoraClip.bag,
            title: l.friendActivityClosed,
            subtitle: l.friendActivityClosedHint,
          )
        : PoraFailureMessage(
            failure,
            title: l.friendActivityFailed,
            onRetry: _store.load,
          );
  }

  List<Widget> _activity(BuildContext context, FriendActivity activity) {
    final l = context.l10n;
    final muted = PoraText.small.copyWith(color: context.colors.textMuted);
    return [
      MetricTiles(
        tiles: [
          MetricTile(
            icon: PhosphorIconsRegular.plus,
            value: '${activity.added}',
            label: l.insightsKpiAdded,
          ),
          MetricTile(
            icon: PhosphorIconsRegular.check,
            value: '${activity.bought}',
            label: l.insightsKpiBought,
          ),
          MetricTile(
            icon: PhosphorIconsRegular.calendarCheck,
            value: '${activity.activeDays}',
            label: l.insightsKpiActiveDays,
          ),
        ],
      ),
      const SizedBox(height: PoraSpacing.md),
      ActivityChart(points: activity.series),
      if (activity.sharedOnly) ...[
        const SizedBox(height: PoraSpacing.sm),
        Text(l.friendActivitySharedOnly, style: muted),
      ],
      const SizedBox(height: PoraSpacing.xl),
      SectionLabel(l.friendActivityRecent),
      if (activity.recent.isEmpty)
        Text(l.friendActivityRecentEmpty, style: muted)
      else
        PoraRowsCard(
          children: [
            for (final action in activity.recent)
              PoraSettingRow(
                icon: action.bought
                    ? PhosphorIconsRegular.check
                    : PhosphorIconsRegular.plus,
                label: action.itemName,
                subtitle: action.bought
                    ? l.friendActivityBought(action.listName)
                    : l.friendActivityAdded(action.listName),
                trailing: Padding(
                  padding: const EdgeInsets.only(left: PoraSpacing.sm),
                  child: Text(_when(action.createdAt), style: muted),
                ),
              ),
          ],
        ),
    ];
  }

  /// Сегодня — время, раньше — дата.
  String _when(DateTime at) {
    final locale = Localizations.localeOf(context).toString();
    return DateUtils.isSameDay(at, DateTime.now())
        ? DateFormat.Hm(locale).format(at)
        : DateFormat.MMMd(locale).format(at);
  }
}
