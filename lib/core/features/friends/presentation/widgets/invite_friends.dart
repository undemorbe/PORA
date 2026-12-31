import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/presentation/friend_actions.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/friends/presentation/widgets/person_row.dart';
import 'package:pora/core/features/groups/domain/entity/group.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/features/groups/presentation/widgets/create_group_sheet.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/pora_rows_card.dart';
import 'package:pora/core/internal/widgets/section_label.dart';

/// «Пригласить» → «Ждём ответа» → «Уже в списке» для одного друга и списка.
class _InviteButton extends StatelessWidget {
  const _InviteButton({
    required this.friend,
    required this.familyId,
    required this.isMember,
  });

  final Friend friend;
  final String familyId;
  final bool isMember;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final store = GetIt.I<FriendsStore>();
    final userId = friend.user.id;
    final invited = friend.invitedFamilyIds.contains(familyId);
    if (isMember || invited) {
      return Text(
        isMember ? l.friendsAlreadyInList : l.friendsWaitingTitle,
        style: PoraText.small.copyWith(color: context.colors.textMuted),
      );
    }
    return Observer(
      builder: (context) {
        final busy = store.busy.contains(
          FriendsStoreIds.invite(userId, familyId),
        );
        return RowButton(
          label: l.settingsInvitePill,
          onPressed: busy
              ? null
              : () => FriendActions.invite(
                  context,
                  userId: userId,
                  familyId: familyId,
                ),
        );
      },
    );
  }
}

/// Друзья на экране приглашения: позвать без ссылки и кода.
class InviteFriendsSection extends StatelessWidget {
  const InviteFriendsSection({super.key, required this.familyId});

  final String familyId;

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final friends = GetIt.I<FriendsStore>().overview?.friends ?? const [];
      if (friends.isEmpty) return const SizedBox.shrink();
      final members = {
        for (final g in GetIt.I<GroupsStore>().groups)
          if (g.familyId == familyId)
            for (final m in g.members) m.id,
      };
      return Padding(
        padding: const EdgeInsets.only(bottom: PoraSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(context.l10n.friendsInviteTitle),
            PoraRowsCard(
              children: [
                for (final f in friends)
                  PersonRow(
                    key: ValueKey(f.user.id),
                    user: f.user,
                    actions: [
                      _InviteButton(
                        friend: f,
                        familyId: familyId,
                        isMember: members.contains(f.user.id),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

/// Выбор списка, куда позвать друга.
Future<void> showInviteToListSheet(BuildContext context, FriendUser user) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _InviteToListSheet(userId: user.id),
    );

class _InviteToListSheet extends StatelessWidget {
  const _InviteToListSheet({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final groups = GetIt.I<GroupsStore>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.xl,
          PoraSpacing.lg,
        ),
        child: Observer(
          builder: (context) {
            final friend = GetIt.I<FriendsStore>().overview?.friend(userId);
            final shared = <String, GroupEntity>{
              for (final g in groups.groups.reversed) ?g.familyId: g,
            }.entries.toList().reversed;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.friendsInvite, style: PoraText.heading),
                const SizedBox(height: PoraSpacing.sm),
                if (shared.isEmpty || friend == null)
                  PoraMessage(
                    clip: PoraClip.bag,
                    title: l.friendsNoSharedLists,
                    actionLabel: l.newList,
                    onAction: () =>
                        showCreateGroupSheet(context, store: groups),
                  )
                else
                  for (final MapEntry(key: familyId, value: g) in shared)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: PoraSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(g.list.name, style: PoraText.itemTitle),
                          ),
                          const SizedBox(width: PoraSpacing.md),
                          _InviteButton(
                            friend: friend,
                            familyId: familyId,
                            isMember: g.members.any((m) => m.id == userId),
                          ),
                        ],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
