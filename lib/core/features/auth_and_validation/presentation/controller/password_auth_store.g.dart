// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'password_auth_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$PasswordAuthStore on _PasswordAuthStoreBase, Store {
  late final _$isRegisteringAtom = Atom(
    name: '_PasswordAuthStoreBase.isRegistering',
    context: context,
  );

  @override
  bool get isRegistering {
    _$isRegisteringAtom.reportRead();
    return super.isRegistering;
  }

  @override
  set isRegistering(bool value) {
    _$isRegisteringAtom.reportWrite(value, super.isRegistering, () {
      super.isRegistering = value;
    });
  }

  late final _$isLoadingAtom = Atom(
    name: '_PasswordAuthStoreBase.isLoading',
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

  late final _$submitAsyncAction = AsyncAction(
    '_PasswordAuthStoreBase.submit',
    context: context,
  );

  @override
  Future<Failure?> submit({required String login, required String password}) {
    return _$submitAsyncAction.run(
      () => super.submit(login: login, password: password),
    );
  }

  late final _$_PasswordAuthStoreBaseActionController = ActionController(
    name: '_PasswordAuthStoreBase',
    context: context,
  );

  @override
  void toggleMode() {
    final _$actionInfo = _$_PasswordAuthStoreBaseActionController.startAction(
      name: '_PasswordAuthStoreBase.toggleMode',
    );
    try {
      return super.toggleMode();
    } finally {
      _$_PasswordAuthStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
isRegistering: ${isRegistering},
isLoading: ${isLoading}
    ''';
  }
}
