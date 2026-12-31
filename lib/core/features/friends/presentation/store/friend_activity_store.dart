import 'package:mobx/mobx.dart';
import 'package:pora/core/features/friends/data/friends_remote.dart';
import 'package:pora/core/features/friends/domain/friend_activity.dart';
import 'package:pora/core/internal/errors/failure.dart';

part 'friend_activity_store.g.dart';

class FriendActivityStore = _FriendActivityStoreBase with _$FriendActivityStore;

/// Активность одного человека; живёт вместе с экраном.
abstract class _FriendActivityStoreBase with Store {
  _FriendActivityStoreBase({required this.remote, required this.userId});

  final FriendsRemote remote;
  final String userId;

  @observable
  int period = 30;

  @observable
  FriendActivity? activity;

  @observable
  Failure? failure;

  int _generation = 0;

  @action
  Future<void> load() async {
    final generation = ++_generation;
    final res = await remote.activity(userId, days: period);
    // Пока шёл запрос, выбрали другой период.
    if (generation != _generation) return;
    if (res.isRight) {
      activity = res.right;
      failure = null;
    } else {
      // Цифры прошлого периода под новым переключателем обманывают.
      activity = null;
      failure = res.left;
    }
  }

  @action
  Future<void> setPeriod(int days) {
    period = days;
    return load();
  }
}
