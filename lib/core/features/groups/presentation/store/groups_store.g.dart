// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'groups_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$GroupsStore on _GroupsStoreBase, Store {
  late final _$groupsAtom = Atom(
    name: '_GroupsStoreBase.groups',
    context: context,
  );

  @override
  ObservableList<GroupEntity> get groups {
    _$groupsAtom.reportRead();
    return super.groups;
  }

  @override
  set groups(ObservableList<GroupEntity> value) {
    _$groupsAtom.reportWrite(value, super.groups, () {
      super.groups = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_GroupsStoreBase.isLoading',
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

  late final _$errorMessageAtom = Atom(
    name: '_GroupsStoreBase.errorMessage',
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

  late final _$usingCacheAtom = Atom(
    name: '_GroupsStoreBase.usingCache',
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

  late final _$currentUserIdAtom = Atom(
    name: '_GroupsStoreBase.currentUserId',
    context: context,
  );

  @override
  String? get currentUserId {
    _$currentUserIdAtom.reportRead();
    return super.currentUserId;
  }

  @override
  set currentUserId(String? value) {
    _$currentUserIdAtom.reportWrite(value, super.currentUserId, () {
      super.currentUserId = value;
    });
  }

  late final _$_loadAsyncAction = AsyncAction(
    '_GroupsStoreBase._load',
    context: context,
  );

  @override
  Future<void> _load() {
    return _$_loadAsyncAction.run(() => super._load());
  }

  late final _$refreshFamilyAsyncAction = AsyncAction(
    '_GroupsStoreBase.refreshFamily',
    context: context,
  );

  @override
  Future<void> refreshFamily(String fid) {
    return _$refreshFamilyAsyncAction.run(() => super.refreshFamily(fid));
  }

  late final _$createGroupAsyncAction = AsyncAction(
    '_GroupsStoreBase.createGroup',
    context: context,
  );

  @override
  Future<String?> createGroup({required String name, required bool shared}) {
    return _$createGroupAsyncAction.run(
      () => super.createGroup(name: name, shared: shared),
    );
  }

  late final _$renameListAsyncAction = AsyncAction(
    '_GroupsStoreBase.renameList',
    context: context,
  );

  @override
  Future<Failure?> renameList(String lid, String name) {
    return _$renameListAsyncAction.run(() => super.renameList(lid, name));
  }

  late final _$deleteGroupAsyncAction = AsyncAction(
    '_GroupsStoreBase.deleteGroup',
    context: context,
  );

  @override
  Future<Failure?> deleteGroup(GroupEntity g) {
    return _$deleteGroupAsyncAction.run(() => super.deleteGroup(g));
  }

  late final _$leaveGroupAsyncAction = AsyncAction(
    '_GroupsStoreBase.leaveGroup',
    context: context,
  );

  @override
  Future<Failure?> leaveGroup(GroupEntity g) {
    return _$leaveGroupAsyncAction.run(() => super.leaveGroup(g));
  }

  @override
  String toString() {
    return '''
groups: ${groups},
isLoading: ${isLoading},
errorMessage: ${errorMessage},
usingCache: ${usingCache},
currentUserId: ${currentUserId}
    ''';
  }
}
