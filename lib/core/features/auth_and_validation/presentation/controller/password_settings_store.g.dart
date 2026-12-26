// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_settings_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$PasswordSettingsStore on _PasswordSettingsStoreBase, Store {
  Computed<bool>? _$hasPasswordComputed;

  @override
  bool get hasPassword => (_$hasPasswordComputed ??= Computed<bool>(
    () => super.hasPassword,
    name: '_PasswordSettingsStoreBase.hasPassword',
  )).value;

  late final _$loginAtom = Atom(
    name: '_PasswordSettingsStoreBase.login',
    context: context,
  );

  @override
  String? get login {
    _$loginAtom.reportRead();
    return super.login;
  }

  @override
  set login(String? value) {
    _$loginAtom.reportWrite(value, super.login, () {
      super.login = value;
    });
  }

  late final _$loadFailureAtom = Atom(
    name: '_PasswordSettingsStoreBase.loadFailure',
    context: context,
  );

  @override
  Failure? get loadFailure {
    _$loadFailureAtom.reportRead();
    return super.loadFailure;
  }

  @override
  set loadFailure(Failure? value) {
    _$loadFailureAtom.reportWrite(value, super.loadFailure, () {
      super.loadFailure = value;
    });
  }

  late final _$isSavingAtom = Atom(
    name: '_PasswordSettingsStoreBase.isSaving',
    context: context,
  );

  @override
  bool get isSaving {
    _$isSavingAtom.reportRead();
    return super.isSaving;
  }

  @override
  set isSaving(bool value) {
    _$isSavingAtom.reportWrite(value, super.isSaving, () {
      super.isSaving = value;
    });
  }

  late final _$loadAsyncAction = AsyncAction(
    '_PasswordSettingsStoreBase.load',
    context: context,
  );

  @override
  Future<void> load() {
    return _$loadAsyncAction.run(() => super.load());
  }

  late final _$saveAsyncAction = AsyncAction(
    '_PasswordSettingsStoreBase.save',
    context: context,
  );

  @override
  Future<Failure?> save({
    required String login,
    required String password,
    required String currentPassword,
  }) {
    return _$saveAsyncAction.run(
      () => super.save(
        login: login,
        password: password,
        currentPassword: currentPassword,
      ),
    );
  }

  @override
  String toString() {
    return '''
login: ${login},
loadFailure: ${loadFailure},
isSaving: ${isSaving},
hasPassword: ${hasPassword}
    ''';
  }
}
