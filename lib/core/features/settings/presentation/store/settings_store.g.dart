// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$SettingsStore on _SettingsStoreBase, Store {
  Computed<String?>? _$profileImageUrlComputed;

  @override
  String? get profileImageUrl =>
      (_$profileImageUrlComputed ??= Computed<String?>(
        () => super.profileImageUrl,
        name: '_SettingsStoreBase.profileImageUrl',
      )).value;

  late final _$userAtom = Atom(
    name: '_SettingsStoreBase.user',
    context: context,
  );

  @override
  UserEntity? get user {
    _$userAtom.reportRead();
    return super.user;
  }

  @override
  set user(UserEntity? value) {
    _$userAtom.reportWrite(value, super.user, () {
      super.user = value;
    });
  }

  late final _$profileImageFileAtom = Atom(
    name: '_SettingsStoreBase.profileImageFile',
    context: context,
  );

  @override
  File? get profileImageFile {
    _$profileImageFileAtom.reportRead();
    return super.profileImageFile;
  }

  @override
  set profileImageFile(File? value) {
    _$profileImageFileAtom.reportWrite(value, super.profileImageFile, () {
      super.profileImageFile = value;
    });
  }

  late final _$isLoadingImageAtom = Atom(
    name: '_SettingsStoreBase.isLoadingImage',
    context: context,
  );

  @override
  bool? get isLoadingImage {
    _$isLoadingImageAtom.reportRead();
    return super.isLoadingImage;
  }

  @override
  set isLoadingImage(bool? value) {
    _$isLoadingImageAtom.reportWrite(value, super.isLoadingImage, () {
      super.isLoadingImage = value;
    });
  }

  late final _$isDeletingAccountAtom = Atom(
    name: '_SettingsStoreBase.isDeletingAccount',
    context: context,
  );

  @override
  bool get isDeletingAccount {
    _$isDeletingAccountAtom.reportRead();
    return super.isDeletingAccount;
  }

  @override
  set isDeletingAccount(bool value) {
    _$isDeletingAccountAtom.reportWrite(value, super.isDeletingAccount, () {
      super.isDeletingAccount = value;
    });
  }

  late final _$isSendingSupportAtom = Atom(
    name: '_SettingsStoreBase.isSendingSupport',
    context: context,
  );

  @override
  bool get isSendingSupport {
    _$isSendingSupportAtom.reportRead();
    return super.isSendingSupport;
  }

  @override
  set isSendingSupport(bool value) {
    _$isSendingSupportAtom.reportWrite(value, super.isSendingSupport, () {
      super.isSendingSupport = value;
    });
  }

  late final _$setProfileImageAsyncAction = AsyncAction(
    '_SettingsStoreBase.setProfileImage',
    context: context,
  );

  @override
  Future<void> setProfileImage() {
    return _$setProfileImageAsyncAction.run(() => super.setProfileImage());
  }

  late final _$getUserMeAsyncAction = AsyncAction(
    '_SettingsStoreBase.getUserMe',
    context: context,
  );

  @override
  Future<void> getUserMe() {
    return _$getUserMeAsyncAction.run(() => super.getUserMe());
  }

  late final _$logoutAsyncAction = AsyncAction(
    '_SettingsStoreBase.logout',
    context: context,
  );

  @override
  Future<void> logout({bool keepQuickSignIn = false}) {
    return _$logoutAsyncAction.run(
      () => super.logout(keepQuickSignIn: keepQuickSignIn),
    );
  }

  late final _$deleteAccountAsyncAction = AsyncAction(
    '_SettingsStoreBase.deleteAccount',
    context: context,
  );

  @override
  Future<bool> deleteAccount() {
    return _$deleteAccountAsyncAction.run(() => super.deleteAccount());
  }

  late final _$sendSupportMessageAsyncAction = AsyncAction(
    '_SettingsStoreBase.sendSupportMessage',
    context: context,
  );

  @override
  Future<bool> sendSupportMessage({
    required String text,
    FeedbackKind kind = FeedbackKind.other,
  }) {
    return _$sendSupportMessageAsyncAction.run(
      () => super.sendSupportMessage(text: text, kind: kind),
    );
  }

  @override
  String toString() {
    return '''
user: ${user},
profileImageFile: ${profileImageFile},
isLoadingImage: ${isLoadingImage},
isDeletingAccount: ${isDeletingAccount},
isSendingSupport: ${isSendingSupport},
profileImageUrl: ${profileImageUrl}
    ''';
  }
}
