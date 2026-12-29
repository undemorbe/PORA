import 'package:pora/core/features/friends/data/friends_remote.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/domain/friend_activity.dart';
import 'package:pora/core/internal/analytics/usage/usage_summary.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

const friendsOverview = FriendsOverview(
  code: 'aB3dE5fG7hJ9',
  friends: [
    Friend(
      user: FriendUser(id: 'mama', name: 'Мама'),
      weekAdded: 12,
      weekBought: 5,
    ),
    Friend(
      user: FriendUser(
        id: 'u-2',
        name: 'Константин',
        surname: 'Длиннофамильный',
      ),
    ),
  ],
  incoming: [
    FriendRequest(
      id: 'r-1',
      user: FriendUser(id: 'olya', name: 'Оля'),
    ),
  ],
  outgoing: [
    FriendRequest(
      id: 'r-2',
      user: FriendUser(id: 'petya', name: 'Петя'),
    ),
  ],
  suggestions: [FriendUser(id: 'papa', name: '')],
  invitations: [
    ListInvitation(
      id: 'i-1',
      listName: 'Дача на выходные',
      inviter: FriendUser(id: 'mama', name: 'Мама'),
    ),
  ],
);

FriendActivity friendActivity({int days = 30, bool sharedOnly = false}) =>
    FriendActivity(
      user: const FriendUser(id: 'mama', name: 'Мама'),
      sharedOnly: sharedOnly,
      added: 42,
      bought: 17,
      days: [
        for (var i = 0; i < days; i++)
          ActivityPoint(
            start: DateTime(2026, 9, 1 + i),
            added: i % 4,
            bought: i % 3,
            active: i % 4 + i % 3 > 0,
          ),
      ],
      recent: [
        FriendAction(
          bought: true,
          itemName: 'Молоко',
          listName: 'Продукты',
          createdAt: DateTime(2026, 9, 30, 12, 5),
        ),
        FriendAction(
          bought: false,
          itemName: 'Хлеб бородинский нарезанный',
          listName: 'Продукты',
          createdAt: DateTime(2026, 9, 29, 9),
        ),
      ],
    );

class FakeFriends implements FriendsRemote {
  FriendsOverview overview = friendsOverview;

  /// Отказ загрузки и отказ действий.
  Failure? loadFailure;
  Failure? failure;
  Either<Failure, FriendActivity>? activityResult;
  bool accepted = false;
  int loads = 0;

  /// Действия по порядку, например `invite u-2 f`.
  final calls = <String>[];

  /// Чего дожидаются ответы.
  Future<void>? gate;

  Future<Either<Failure, T>> _do<T>(String call, T value) async {
    calls.add(call);
    final refused = failure;
    if (gate case final gate?) await gate;
    return refused == null ? Right(value) : Left(refused);
  }

  Future<Either<Failure, Success>> _send(String call) =>
      _do(call, const ServerSuccess());

  @override
  Future<Either<Failure, FriendsOverview>> load() async {
    loads++;
    final answer = overview;
    final refused = loadFailure;
    if (gate case final gate?) await gate;
    return refused == null ? Right(answer) : Left(refused);
  }

  @override
  Future<Either<Failure, Success>> setShareActivity({required bool value}) =>
      _send('share $value');

  @override
  Future<Either<Failure, FriendRequestResult>> addByCode(String code) => _do(
    'code $code',
    (accepted: accepted, user: const FriendUser(id: 'new', name: 'Новый')),
  );

  @override
  Future<Either<Failure, FriendRequestResult>> addMember(String userId) => _do(
    'add $userId',
    (accepted: accepted, user: FriendUser(id: userId, name: '')),
  );

  @override
  Future<Either<Failure, Success>> answerRequest(
    String id, {
    required bool accept,
  }) => _send('request $id $accept');

  @override
  Future<Either<Failure, Success>> cancelRequest(String id) =>
      _send('cancel $id');

  @override
  Future<Either<Failure, Success>> answerInvitation(
    String id, {
    required bool accept,
  }) => _send('invitation $id $accept');

  @override
  Future<Either<Failure, Success>> invite({
    required String userId,
    required String familyId,
  }) => _send('invite $userId $familyId');

  @override
  Future<Either<Failure, Success>> remove(String userId) =>
      _send('remove $userId');

  @override
  Future<Either<Failure, FriendActivity>> activity(
    String userId, {
    required int days,
  }) async {
    calls.add('activity $userId $days');
    if (gate case final gate?) await gate;
    return activityResult ?? Right(friendActivity(days: days));
  }
}
