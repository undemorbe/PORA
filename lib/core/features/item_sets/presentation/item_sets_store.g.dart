// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_sets_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ItemSetsStore on _ItemSetsStoreBase, Store {
  late final _$ownAtom = Atom(name: '_ItemSetsStoreBase.own', context: context);

  @override
  List<ItemSetEntity> get own {
    _$ownAtom.reportRead();
    return super.own;
  }

  @override
  set own(List<ItemSetEntity> value) {
    _$ownAtom.reportWrite(value, super.own, () {
      super.own = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ItemSetsStoreBase.isLoading',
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

  late final _$usingCacheAtom = Atom(
    name: '_ItemSetsStoreBase.usingCache',
    context: context,
  );

  @override
  bool get usingCache {
    _$usingCacheAtom.reportRead();
    return super.usingCache;
  }

  @override
  set usingCache(bool value) {
    _$usingCacheAtom.reportWrite(value, super.usingCache, () {
      super.usingCache = value;
    });
  }

  late final _$failureAtom = Atom(
    name: '_ItemSetsStoreBase.failure',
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
    '_ItemSetsStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$saveAsyncAction = AsyncAction(
    '_ItemSetsStoreBase.save',
    context: context,
  );

  @override
  Future<Either<Failure, Success>> save({
    String? id,
    required String name,
    required String? familyId,
    required List<ItemSetLine> lines,
  }) {
    return _$saveAsyncAction.run(
      () => super.save(id: id, name: name, familyId: familyId, lines: lines),
    );
  }

  late final _$deleteAsyncAction = AsyncAction(
    '_ItemSetsStoreBase.delete',
    context: context,
  );

  @override
  Future<Either<Failure, Success>> delete(String id) {
    return _$deleteAsyncAction.run(() => super.delete(id));
  }

  late final _$_ItemSetsStoreBaseActionController = ActionController(
    name: '_ItemSetsStoreBase',
    context: context,
  );

  @override
  void reset() {
    final _$actionInfo = _$_ItemSetsStoreBaseActionController.startAction(
      name: '_ItemSetsStoreBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$_ItemSetsStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
own: ${own},
isLoading: ${isLoading},
usingCache: ${usingCache},
failure: ${failure}
    ''';
  }
}
