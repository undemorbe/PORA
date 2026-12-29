import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/features/groups/presentation/store/groups_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_guard.dart';
import 'package:pora/core/internal/widgets/deletion_dialogue.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Действия с друзьями вместе с их сообщениями: одни и те же на экране
/// друзей, в активности и в приглашении.
abstract final class FriendActions {
  static FriendsStore get _store => GetIt.I<FriendsStore>();

  /// 409 у каждого действия значит своё; общий текст «данные изменились»
  /// ничего не объясняет.
  static FailureText explain(
    AppLocalizations l,
    Failure failure, {
    required String conflict,
  }) => failure is ApiFailure && failure.code == ApiErrorCode.conflict
      ? FailureText(conflict)
      : FailureText.of(l, failure, title: l.changeFailed);

  /// `true` — получилось. Неудачу объясняет снекбар.
  static Future<bool> _run<T>(
    BuildContext context,
    Future<Either<Failure, T>?> Function() call, {
    String? Function(T result)? done,
    String? conflict,
  }) async {
    if (!await ConnectivityGuard.checkWrite(context)) return false;
    final res = await call();
    if (res == null) return false;
    if (!context.mounted) return res.isRight;
    final l = context.l10n;
    if (res.isLeft) {
      PoraSnackbar.failureText(
        context,
        explain(l, res.left, conflict: conflict ?? l.errorConflict),
      );
      return false;
    }
    if (done?.call(res.right) case final message?) {
      PoraSnackbar.show(context, message: message, type: PoraSnackType.success);
    }
    return true;
  }

  static Future<bool> addMember(BuildContext context, String userId) {
    final l = context.l10n;
    return _run(
      context,
      () => _store.addMember(userId),
      done: (r) => r.accepted ? l.friendsNowFriends : l.friendsRequestSent,
      conflict: l.friendsRequestExists,
    );
  }

  static Future<bool> answerRequest(
    BuildContext context,
    FriendRequest request, {
    required bool accept,
  }) {
    final l = context.l10n;
    return _run(
      context,
      () => _store.answerRequest(request.id, accept: accept),
      done: (_) => accept ? l.friendsNowFriends : null,
    );
  }

  static Future<bool> cancelRequest(BuildContext context, String id) =>
      _run(context, () => _store.cancelRequest(id));

  static Future<bool> answerInvitation(
    BuildContext context,
    ListInvitation invitation, {
    required bool accept,
  }) async {
    final l = context.l10n;
    final ok = await _run(
      context,
      () => _store.answerInvitation(invitation.id, accept: accept),
      done: (_) => accept ? l.connectionSuccess : null,
    );
    if (ok && accept) await GetIt.I<GroupsStore>().load();
    return ok;
  }

  static Future<bool> invite(
    BuildContext context, {
    required String userId,
    required String familyId,
  }) {
    final l = context.l10n;
    return _run<Success>(
      context,
      () => _store.invite(userId: userId, familyId: familyId),
      done: (_) => l.friendsInviteSent,
      conflict: l.friendsInviteExists,
    );
  }

  static Future<bool> setShareActivity(
    BuildContext context, {
    required bool value,
  }) => _run(context, () => _store.setShareActivity(value: value));

  /// Спрашивает и удаляет; [onRemoved] — когда друга уже нет.
  static Future<void> remove(
    BuildContext context,
    String userId, {
    required VoidCallback onRemoved,
  }) => showAdaptiveDialog<void>(
    context: context,
    builder: (_) => DeletionDialogue(
      title: context.l10n.friendsRemoveTitle,
      actionLabel: context.l10n.friendsRemove,
      onDelete: () async {
        if (!context.mounted) return;
        final ok = await _run(context, () => _store.remove(userId));
        if (ok && context.mounted) onRemoved();
      },
    ),
  );
}
