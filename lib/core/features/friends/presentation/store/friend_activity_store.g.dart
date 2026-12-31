// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friend_activity_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$FriendActivityStore on _FriendActivityStoreBase, Store {
  late final _$periodAtom = Atom(
    name: '_FriendActivityStoreBase.period',
    context: context,
  );

  @override
  int get period {
    _$periodAtom.reportRead();
    return super.period;
  }

  @override
  set period(int value) {
    _$periodAtom.reportWrite(value, super.period, () {
      super.period = value;
    });
  }

  late final _$activityAtom = Atom(
    name: '_FriendActivityStoreBase.activity',
    context: context,
  );

  @override
  FriendActivity? get activity {
    _$activityAtom.reportRead();
    return super.activity;
  }

  @override
  set activity(FriendActivity? value) {
    _$activityAtom.reportWrite(value, super.activity, () {
      super.activity = value;
    });
  }

  late final _$failureAtom = Atom(
    name: '_FriendActivityStoreBase.failure',
    context: context,
  );

  @override
  Failure? get failure {
    _$failureAtom.reportRead();
    return super.failure;
  }

  @override
  set failure(Failure? value) {
    _$failureAtom.reportWrite(value, super.failure, () {
      super.failure = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_FriendActivityStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$_FriendActivityStoreBaseActionController = ActionController(
    name: '_FriendActivityStoreBase',
    context: context,
  );

  @override
  Future<void> setPeriod(int days) {
    final _$actionInfo = _$_FriendActivityStoreBaseActionController.startAction(
      name: '_FriendActivityStoreBase.setPeriod',
    );
    try {
      return super.setPeriod(days);
    } finally {
      _$_FriendActivityStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
period: ${period},
activity: ${activity},
failure: ${failure}
    ''';
  }
}
