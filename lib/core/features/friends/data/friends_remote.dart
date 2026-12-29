import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/domain/friend_activity.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_mapper.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/network/api_client/api_client.dart';

/// Чем кончилась заявка в друзья.
typedef FriendRequestResult = ({bool accepted, FriendUser user});

abstract class FriendsRemote {
  Future<Either<Failure, FriendsOverview>> load();
  Future<Either<Failure, Success>> setShareActivity({required bool value});

  /// `accepted` — человек уже звал меня сам, мы сразу друзья.
  Future<Either<Failure, FriendRequestResult>> addByCode(String code);

  /// Только для тех, с кем есть общий список.
  Future<Either<Failure, FriendRequestResult>> addMember(String userId);
  Future<Either<Failure, Success>> answerRequest(
    String id, {
    required bool accept,
  });
  Future<Either<Failure, Success>> cancelRequest(String id);
  Future<Either<Failure, Success>> answerInvitation(
    String id, {
    required bool accept,
  });
  Future<Either<Failure, Success>> invite({
    required String userId,
    required String familyId,
  });
  Future<Either<Failure, Success>> remove(String userId);
  Future<Either<Failure, FriendActivity>> activity(
    String userId, {
    required int days,
  });
}

class FriendsRemoteImpl implements FriendsRemote {
  const FriendsRemoteImpl({required this.apiClient});

  final ApiClient apiClient;

  Future<Either<Failure, T>> _run<T>(Future<T> Function() call) async {
    try {
      return Right(await call());
    } catch (e, s) {
      return Left(FailureMapper.map(e, s));
    }
  }

  Future<Either<Failure, Success>> _send(Future<void> Function() call) =>
      _run(() async {
        await call();
        return const ServerSuccess();
      });

  static String _answer(bool accept) => accept ? 'accept' : 'decline';

  static Map<String, dynamic> _object(Object? res) {
    if (res is! Map) throw const FormatException('friends: not an object');
    return Map<String, dynamic>.from(res);
  }

  @override
  Future<Either<Failure, FriendsOverview>> load() => _run(
    () async => FriendsOverview.fromJson(_object(await apiClient.getFriends())),
  );

  @override
  Future<Either<Failure, Success>> setShareActivity({required bool value}) =>
      _send(
        () => apiClient.updateFriendSettings(body: {'share-activity': value}),
      );

  Future<Either<Failure, FriendRequestResult>> _add(
    Map<String, dynamic> body,
  ) => _run(() async {
    final res = _object(await apiClient.requestFriend(body: body));
    return (
      accepted: res['status'] == 'accepted',
      user: FriendUser.fromJson(_object(res['user'])),
    );
  });

  @override
  Future<Either<Failure, FriendRequestResult>> addByCode(String code) =>
      _add({'code': code});

  @override
  Future<Either<Failure, FriendRequestResult>> addMember(String userId) =>
      _add({'user-id': userId});

  @override
  Future<Either<Failure, Success>> answerRequest(
    String id, {
    required bool accept,
  }) => _send(
    () => apiClient.answerFriendRequest(id: id, answer: _answer(accept)),
  );

  @override
  Future<Either<Failure, Success>> cancelRequest(String id) =>
      _send(() => apiClient.cancelFriendRequest(id: id));

  @override
  Future<Either<Failure, Success>> answerInvitation(
    String id, {
    required bool accept,
  }) => _send(
    () => apiClient.answerListInvitation(id: id, answer: _answer(accept)),
  );

  @override
  Future<Either<Failure, Success>> invite({
    required String userId,
    required String familyId,
  }) => _send(
    () => apiClient.inviteFriend(userId: userId, body: {'family-id': familyId}),
  );

  @override
  Future<Either<Failure, Success>> remove(String userId) =>
      _send(() => apiClient.removeFriend(userId: userId));

  @override
  Future<Either<Failure, FriendActivity>> activity(
    String userId, {
    required int days,
  }) => _run(
    () async => FriendActivity.fromJson(
      _object(
        await apiClient.getFriendActivity(
          userId: userId,
          days: days,
          tzOffset: DateTime.now().timeZoneOffset.inMinutes,
        ),
      ),
    ),
  );
}
