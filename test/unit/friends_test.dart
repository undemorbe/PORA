import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/features/friends/domain/friend_activity.dart';
import 'package:pora/core/features/friends/presentation/store/friend_activity_store.dart';
import 'package:pora/core/features/friends/presentation/store/friends_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

import '../helpers/fake_friends.dart';

void main() {
  test('overview is read from the server answer', () {
    const user = {'id': 'u', 'name': 'Мама', 'surname': 'П', 'image-url': null};
    final o = FriendsOverview.fromJson({
      'code': 'abc',
      'share-activity': false,
      'friends': [
        {
          'user': user,
          'week-added': 3,
          'week-bought': 2,
          'last-active-at': '2026-12-01T10:00:00Z',
          'invited-family-ids': ['f'],
        },
      ],
      'incoming': [
        {'id': 'r', 'user': user, 'created-at': '2026-12-01T10:00:00Z'},
      ],
      'outgoing': <Object>[],
      'suggestions': [user],
      'invitations': [
        {
          'id': 'i',
          'family-id': 'f',
          'family-name': 'Дача',
          'inviter': user,
          'created-at': '2026-12-01T10:00:00Z',
        },
      ],
    });
    expect(o.shareActivity, isFalse);
    expect(o.waiting, 2);
    expect(o.friend('u')!.user.fullName, 'Мама П');
    expect(o.friend('u')!.invitedFamilyIds, ['f']);
    expect(o.friend('other'), isNull);
    expect(o.invitations.single.listName, 'Дача');
  });

  test('activity is read from the server answer', () {
    final a = FriendActivity.fromJson({
      'user': {'id': 'u', 'name': ''},
      'scope': 'shared',
      'added': 2,
      'bought': 1,
      'days': [
        {'date': '2026-12-01', 'added': 2, 'bought': 1},
        {'date': '2026-12-02', 'added': 0, 'bought': 0},
      ],
      'recent': [
        {
          'kind': 'bought',
          'item-name': 'Хлеб',
          'list-name': 'Дом',
          'created-at': '2026-12-01T10:00:00Z',
        },
      ],
    });
    expect(a.sharedOnly, isTrue);
    expect(a.activeDays, 1);
    expect(a.recent.single.bought, isTrue);
    expect(a.series, hasLength(2));
  });

  test('a long period is drawn by weeks without losing anything', () {
    final a = friendActivity(days: 90);
    expect(a.series.length, lessThan(15));
    int sum(Iterable<int> v) => v.fold(0, (x, y) => x + y);
    expect(sum(a.series.map((p) => p.added)), sum(a.days.map((p) => p.added)));
  });

  group('FriendsStore', () {
    late FakeFriends remote;
    late FriendsStore store;
    setUp(() {
      remote = FakeFriends();
      store = FriendsStore(remote: remote);
    });

    test('a failed refresh keeps what is already shown', () async {
      await store.load();
      expect(store.waiting, 2);
      remote.loadFailure = const NetworkFailure();
      await store.load();
      expect(store.overview, isNotNull);
      expect(store.failure, isA<NetworkFailure>());
    });

    test('the same action is not sent twice', () async {
      final gate = Completer<void>();
      remote.gate = gate.future;
      final first = store.invite(userId: 'u', familyId: 'f');
      expect(await store.invite(userId: 'u', familyId: 'f'), isNull);
      gate.complete();
      expect((await first)!.isRight, isTrue);
      expect(remote.calls, ['invite u f']);
      expect(store.busy, isEmpty);
    });

    for (final (failure, loads) in <(Failure?, int)>[
      (null, 1),
      (const ApiFailure(code: ApiErrorCode.notFound, message: ''), 1),
      (const NetworkFailure(), 0),
    ]) {
      test('after ${failure.runtimeType} reloads $loads times', () async {
        remote.failure = failure;
        await store.answerRequest('r-1', accept: true);
        expect(remote.loads, loads);
      });
    }

    test('an answer that comes after logout is dropped', () async {
      final gate = Completer<void>();
      remote.gate = gate.future;
      final loading = store.load();
      final action = store.remove('mama');
      store.reset();
      gate.complete();
      await loading;
      await action;
      expect(store.overview, isNull);
      expect(store.isLoading, isFalse);
      expect(remote.loads, 1);
    });
  });

  test('activity: the answer for the previous period is ignored', () async {
    final remote = FakeFriends();
    final store = FriendActivityStore(remote: remote, userId: 'mama');
    final slow = Completer<void>();
    remote.gate = slow.future;
    final first = store.load();
    remote.gate = null;
    await store.setPeriod(7);
    expect(store.activity!.days, hasLength(7));
    slow.complete();
    await first;
    expect(store.activity!.days, hasLength(7));

    remote.activityResult = Left(const NetworkFailure());
    await store.load();
    expect(store.failure, isA<NetworkFailure>());
  });
}
