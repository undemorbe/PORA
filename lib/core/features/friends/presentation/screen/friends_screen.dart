import 'package:auto_route/auto_route.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/presentation/friend_actions.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/friends/presentation/widgets/add_friend_sheet.dart';
import 'package:pora/core/features/friends/presentation/widgets/person_row.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/pora_setting_row.dart';
import 'package:pora/core/internal/widgets/responsive.dart';
import 'package:pora/core/internal/widgets/screen_back_header.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// Друзья: приглашения и заявки, требующие ответа, затем сами друзья.
@RoutePage()
class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<FriendsPage> createState() => _FriendsPageState();
}

class _FriendsPageState extends State<FriendsPage> {
  final _store = GetIt.I<FriendsStore>();

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  void _open(FriendUser user) => context.router.push(
    FriendActivityRoute(userId: user.id, name: user.fullName),
  );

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
                final data = _store.overview;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    PoraSpacing.screen,
                    PoraSpacing.sm,
                    PoraSpacing.screen,
                    PoraSpacing.xxl,
                  ),
                  children: [
                    ScreenBackHeader(
                      title: l.friendsTitle,
                      trailing: IconButton(
                        onPressed: data == null
                            ? null
                            : () => showAddFriendSheet(context),
                        tooltip: l.friendsAddTitle,
                        icon: const Icon(
                          PhosphorIconsRegular.userPlus,
                          size: 26,
                        ),
                      ),
                    ),
                    const SizedBox(height: PoraSpacing.lg),
                    if (data != null)
                      ..._content(context, data)
                    else if (_store.failure case final failure?)
                      PoraFailureMessage(
                        failure,
                        title: l.friendsLoadFailed,
                        onRetry: _store.load,
                      )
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

  List<Widget> _content(BuildContext context, FriendsOverview data) {
    final l = context.l10n;
    return [
      _section(l.friendsInvitationsTitle, [
        for (final i in data.invitations)
          _waiting(
            id: i.id,
            user: i.inviter,
            title: i.listName,
            subtitle: l.friendsInvitedBy(friendName(context, i.inviter)),
            answer: (accept) =>
                FriendActions.answerInvitation(context, i, accept: accept),
          ),
      ]),
      _section(l.friendsIncomingTitle, [
        for (final r in data.incoming)
          _waiting(
            id: r.id,
            user: r.user,
            answer: (accept) =>
                FriendActions.answerRequest(context, r, accept: accept),
          ),
      ]),
      if (data.friends.isEmpty)
        PoraMessage(
          clip: PoraClip.bag,
          title: l.friendsEmptyTitle,
          subtitle: l.friendsEmptyHint,
          actionLabel: l.friendsAddTitle,
          onAction: () => showAddFriendSheet(context),
        )
      else
        _section(null, [
          for (final f in data.friends)
            PersonRow(
              key: ValueKey(f.user.id),
              user: f.user,
              subtitle: f.weekAdded + f.weekBought == 0
                  ? l.friendsWeekNone
                  : l.friendsWeek(f.weekAdded, f.weekBought),
              trailing: const PoraChevron(),
              onTap: () => _open(f.user),
            ),
        ]),
      _section(l.friendsSuggestionsTitle, [
        for (final u in data.suggestions)
          PersonRow(
            key: ValueKey(u.id),
            user: u,
            onTap: () => _open(u),
            actions: [
              RowButton(
                label: l.friendsAdd,
                onPressed: _store.busy.contains(u.id)
                    ? null
                    : () => FriendActions.addMember(context, u.id),
              ),
            ],
          ),
      ]),
      _section(l.friendsWaitingTitle, [
        for (final r in data.outgoing)
          PersonRow(
            key: ValueKey(r.id),
            user: r.user,
            actions: [
              RowButton(
                label: l.friendsCancelRequest,
                primary: false,
                onPressed: _store.busy.contains(r.id)
                    ? null
                    : () => FriendActions.cancelRequest(context, r.id),
              ),
            ],
          ),
      ]),
      PoraRowsCard(
        children: [
          SwitchListTile(
            value: data.shareActivity,
            onChanged: _store.busy.contains(FriendsStoreIds.shareActivity)
                ? null
                : (v) => FriendActions.setShareActivity(context, value: v),
            title: Text(l.friendsShareActivity, style: PoraText.itemTitle),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: PoraSpacing.xs),
              child: Text(
                l.friendsShareActivityHint,
                style: PoraText.small.copyWith(color: context.colors.textMuted),
              ),
            ),
          ),
        ],
      ),
    ];
  }

  Widget _section(String? title, List<Widget> rows) => rows.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: PoraSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null) SectionLabel(title),
              PoraRowsCard(children: rows),
            ],
          ),
        );

  /// Строка, на которую ждут ответа.
  Widget _waiting({
    required String id,
    required FriendUser user,
    required void Function(bool accept) answer,
    String? title,
    String? subtitle,
  }) {
    final l = context.l10n;
    final busy = _store.busy.contains(id);
    return PersonRow(
      key: ValueKey(id),
      user: user,
      title: title,
      subtitle: subtitle,
      actions: [
        RowButton(
          label: l.friendsAccept,
          onPressed: busy ? null : () => answer(true),
        ),
        RowButton(
          label: l.friendsDecline,
          primary: false,
          onPressed: busy ? null : () => answer(false),
        ),
      ],
    );
  }
}
