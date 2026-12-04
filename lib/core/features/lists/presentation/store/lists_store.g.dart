// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lists_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ListStore on _ListStoreBase, Store {
  Computed<List<ProductEntity>>? _$toBuyComputed;

  @override
  List<ProductEntity> get toBuy =>
      (_$toBuyComputed ??= Computed<List<ProductEntity>>(
        () => super.toBuy,
        name: '_ListStoreBase.toBuy',
      )).value;
  Computed<List<ProductEntity>>? _$tilesComputed;

  @override
  List<ProductEntity> get tiles =>
      (_$tilesComputed ??= Computed<List<ProductEntity>>(
        () => super.tiles,
        name: '_ListStoreBase.tiles',
      )).value;
  Computed<List<MemberEntity>>? _$derivedMembersComputed;

  @override
  List<MemberEntity> get derivedMembers =>
      (_$derivedMembersComputed ??= Computed<List<MemberEntity>>(
        () => super.derivedMembers,
        name: '_ListStoreBase.derivedMembers',
      )).value;

  late final _$listAtom = Atom(name: '_ListStoreBase.list', context: context);

  @override
  ListEntity? get list {
    _$listAtom.reportRead();
    return super.list;
  }

  @override
  set list(ListEntity? value) {
    _$listAtom.reportWrite(value, super.list, () {
      super.list = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_ListStoreBase.isLoading',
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

  late final _$isSuccessAtom = Atom(
    name: '_ListStoreBase.isSuccess',
    context: context,
  );

  @override
  bool? get isSuccess {
    _$isSuccessAtom.reportRead();
    return super.isSuccess;
  }

  @override
  set isSuccess(bool? value) {
    _$isSuccessAtom.reportWrite(value, super.isSuccess, () {
      super.isSuccess = value;
    });
  }

  late final _$errorMessageAtom = Atom(
    name: '_ListStoreBase.errorMessage',
    context: context,
  );

  @override
  String? get errorMessage {
    _$errorMessageAtom.reportRead();
    return super.errorMessage;
  }

  @override
  set errorMessage(String? value) {
    _$errorMessageAtom.reportWrite(value, super.errorMessage, () {
      super.errorMessage = value;
    });
  }

  late final _$isSelfUpdatedAtom = Atom(
    name: '_ListStoreBase.isSelfUpdated',
    context: context,
  );

  @override
  bool? get isSelfUpdated {
    _$isSelfUpdatedAtom.reportRead();
    return super.isSelfUpdated;
  }

  @override
  set isSelfUpdated(bool? value) {
    _$isSelfUpdatedAtom.reportWrite(value, super.isSelfUpdated, () {
      super.isSelfUpdated = value;
    });
  }

  late final _$usingCacheAtom = Atom(
    name: '_ListStoreBase.usingCache',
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

  late final _$lastWriteQueuedAtom = Atom(
    name: '_ListStoreBase.lastWriteQueued',
    context: context,
  );

  @override
  bool get lastWriteQueued {
    _$lastWriteQueuedAtom.reportRead();
    return super.lastWriteQueued;
  }

  @override
  set lastWriteQueued(bool value) {
    _$lastWriteQueuedAtom.reportWrite(value, super.lastWriteQueued, () {
      super.lastWriteQueued = value;
    });
  }

  late final _$queryAtom = Atom(name: '_ListStoreBase.query', context: context);

  @override
  String get query {
    _$queryAtom.reportRead();
    return super.query;
  }

  @override
  set query(String value) {
    _$queryAtom.reportWrite(value, super.query, () {
      super.query = value;
    });
  }

  late final _$getConcreteListAsyncAction = AsyncAction(
    '_ListStoreBase.getConcreteList',
    context: context,
  );

  @override
  Future<void> getConcreteList({required String lid}) {
    return _$getConcreteListAsyncAction.run(
      () => super.getConcreteList(lid: lid),
    );
  }

  late final _$toggleItemBoughtAsyncAction = AsyncAction(
    '_ListStoreBase.toggleItemBought',
    context: context,
  );

  @override
  Future<bool> toggleItemBought({required String itemId}) {
    return _$toggleItemBoughtAsyncAction.run(
      () => super.toggleItemBought(itemId: itemId),
    );
  }

  late final _$quickAddAsyncAction = AsyncAction(
    '_ListStoreBase.quickAdd',
    context: context,
  );

  @override
  Future<List<QuickAddItem>> quickAdd({
    required String lid,
    required String input,
  }) {
    return _$quickAddAsyncAction.run(
      () => super.quickAdd(lid: lid, input: input),
    );
  }

  late final _$_ListStoreBaseActionController = ActionController(
    name: '_ListStoreBase',
    context: context,
  );

  @override
  void clearQueuedFlag() {
    final _$actionInfo = _$_ListStoreBaseActionController.startAction(
      name: '_ListStoreBase.clearQueuedFlag',
    );
    try {
      return super.clearQueuedFlag();
    } finally {
      _$_ListStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setQuery(String value) {
    final _$actionInfo = _$_ListStoreBaseActionController.startAction(
      name: '_ListStoreBase.setQuery',
    );
    try {
      return super.setQuery(value);
    } finally {
      _$_ListStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearQuery() {
    final _$actionInfo = _$_ListStoreBaseActionController.startAction(
      name: '_ListStoreBase.clearQuery',
    );
    try {
      return super.clearQuery();
    } finally {
      _$_ListStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
list: ${list},
isLoading: ${isLoading},
isSuccess: ${isSuccess},
errorMessage: ${errorMessage},
isSelfUpdated: ${isSelfUpdated},
usingCache: ${usingCache},
lastWriteQueued: ${lastWriteQueued},
query: ${query},
toBuy: ${toBuy},
tiles: ${tiles},
derivedMembers: ${derivedMembers}
    ''';
  }
}
