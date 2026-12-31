// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'friends_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$FriendsStore on _FriendsStoreBase, Store {
  Computed<int>? _$waitingComputed;

  @override
  int get waiting => (_$waitingComputed ??= Computed<int>(
    () => super.waiting,
    name: '_FriendsStoreBase.waiting',
  )).value;

  late final _$overviewAtom = Atom(
    name: '_FriendsStoreBase.overview',
    context: context,
  );

  @override
  FriendsOverview? get overview {
    _$overviewAtom.reportRead();
    return super.overview;
  }

  @override
  set overview(FriendsOverview? value) {
    _$overviewAtom.reportWrite(value, super.overview, () {
      super.overview = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_FriendsStoreBase.isLoading',
    context: context,
  );

  @override
  bool get isLoading {
    _$isLoadingAtom.reportRead();
    return super.isLoading;
  }

  @override
  set isLoading(bool value) {
    _$isLoadingAtom.reportWrite(value, super.isLoading, () {
      super.isLoading = value;
    });
  }

  late final _$failureAtom = Atom(
    name: '_FriendsStoreBase.failure',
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
    '_FriendsStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$_changeAsyncAction = AsyncAction(
    '_FriendsStoreBase._change',
    context: context,
  );

  @override
  Future<Either<Failure, T>?> _change<T>(
    String id,
    Future<Either<Failure, T>> Function() call,
  ) {
    return _$_changeAsyncAction.run(() => super._change<T>(id, call));
  }

  late final _$_FriendsStoreBaseActionController = ActionController(
    name: '_FriendsStoreBase',
    context: context,
  );

  @override
  void reset() {
    final _$actionInfo = _$_FriendsStoreBaseActionController.startAction(
      name: '_FriendsStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$_FriendsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
overview: ${overview},
isLoading: ${isLoading},
failure: ${failure},
waiting: ${waiting}
    ''';
  }
}
