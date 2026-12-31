import 'package:mobx/mobx.dart';
import 'package:pora/core/features/friends/data/friends_remote.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

part 'friends_store.g.dart';

/// Ключи [FriendsStore.busy] для действий, у которых нет своего ID.
abstract final class FriendsStoreIds {
  static const addByCode = 'code';
  static const shareActivity = 'share-activity';
  static String invite(String userId, String familyId) => '$userId/$familyId';
}

class FriendsStore = _FriendsStoreBase with _$FriendsStore;

/// Друзья, заявки и приглашения. Один на приложение: счётчик на главном
/// экране и экран друзей показывают одно и то же.
abstract class _FriendsStoreBase with Store {
  _FriendsStoreBase({required this.remote});

  final FriendsRemote remote;

  /// `null` — ещё не загружали.
  @observable
  FriendsOverview? overview;

  @observable
  bool isLoading = false;

  @observable
  Failure? failure;

  /// Заявки, приглашения и люди, по которым сейчас идёт запрос.
  final busy = ObservableSet<String>();

  /// Растёт при каждой загрузке и выходе: ответ на старый запрос не
  /// перезаписывает новые данные и не достаётся другому пользователю.
  int _generation = 0;

  /// Растёт только при выходе из аккаунта.
  int _session = 0;

  @computed
  int get waiting => overview?.waiting ?? 0;

  @action
  Future<void> load() async {
    final generation = ++_generation;
    isLoading = true;
    final res = await remote.load();
    if (generation != _generation) return;
    if (res.isRight) {
      overview = res.right;
      failure = null;
    } else {
      // Уже показанное не прячем: сбой связи не отменяет друзей.
      failure = res.left;
    }
    isLoading = false;
  }

  /// Выход из аккаунта.
  @action
  void reset() {
    _generation++;
    _session++;
    overview = null;
    failure = null;
    isLoading = false;
    busy.clear();
  }

  /// Действие над [id], затем свежий экран. Перечитываем и после отказа:
  /// чаще всего он значит, что другой человек уже всё изменил.
  @action
  Future<Either<Failure, T>?> _change<T>(
    String id,
    Future<Either<Failure, T>> Function() call,
  ) async {
    if (!busy.add(id)) return null;
    final session = _session;
    try {
      final res = await call();
      final offline =
          res.isLeft &&
          (res.left is NetworkFailure || res.left is TimeoutFailure);
      if (!offline && session == _session) await load();
      return res;
    } finally {
      busy.remove(id);
    }
  }

  /// `null` — такой запрос уже идёт. То же у остальных действий.
  Future<Either<Failure, FriendRequestResult>?> addByCode(String code) =>
      _change(FriendsStoreIds.addByCode, () => remote.addByCode(code));

  Future<Either<Failure, FriendRequestResult>?> addMember(String userId) =>
      _change(userId, () => remote.addMember(userId));

  Future<Either<Failure, Success>?> answerRequest(
    String id, {
    required bool accept,
  }) => _change(id, () => remote.answerRequest(id, accept: accept));

  Future<Either<Failure, Success>?> cancelRequest(String id) =>
      _change(id, () => remote.cancelRequest(id));

  Future<Either<Failure, Success>?> answerInvitation(
    String id, {
    required bool accept,
  }) => _change(id, () => remote.answerInvitation(id, accept: accept));

  Future<Either<Failure, Success>?> invite({
    required String userId,
    required String familyId,
  }) => _change(
    FriendsStoreIds.invite(userId, familyId),
    () => remote.invite(userId: userId, familyId: familyId),
  );

  Future<Either<Failure, Success>?> remove(String userId) =>
      _change(userId, () => remote.remove(userId));

  Future<Either<Failure, Success>?> setShareActivity({required bool value}) =>
      _change(
        FriendsStoreIds.shareActivity,
        () => remote.setShareActivity(value: value),
      );
}
