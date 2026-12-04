// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$SubscriptionStore on _SubscriptionStoreBase, Store {
  Computed<bool>? _$isPremiumComputed;

  @override
  bool get isPremium => (_$isPremiumComputed ??= Computed<bool>(
    () => super.isPremium,
    name: '_SubscriptionStoreBase.isPremium',
  )).value;

  late final _$statusAtom = Atom(
    name: '_SubscriptionStoreBase.status',
    context: context,
  );

  @override
  SubscriptionEntity? get status {
    _$statusAtom.reportRead();
    return super.status;
  }

  @override
  set status(SubscriptionEntity? value) {
    _$statusAtom.reportWrite(value, super.status, () {
      super.status = value;
    });
  }

  late final _$plansAtom = Atom(
    name: '_SubscriptionStoreBase.plans',
    context: context,
  );

  @override
  List<PremiumPlan> get plans {
    _$plansAtom.reportRead();
    return super.plans;
  }

  @override
  set plans(List<PremiumPlan> value) {
    _$plansAtom.reportWrite(value, super.plans, () {
      super.plans = value;
    });
  }

  late final _$plansLoadingAtom = Atom(
    name: '_SubscriptionStoreBase.plansLoading',
    context: context,
  );

  @override
  bool get plansLoading {
    _$plansLoadingAtom.reportRead();
    return super.plansLoading;
  }

  @override
  set plansLoading(bool value) {
    _$plansLoadingAtom.reportWrite(value, super.plansLoading, () {
      super.plansLoading = value;
    });
  }

  late final _$busyAtom = Atom(
    name: '_SubscriptionStoreBase.busy',
    context: context,
  );

  @override
  bool get busy {
    _$busyAtom.reportRead();
    return super.busy;
  }

  @override
  set busy(bool value) {
    _$busyAtom.reportWrite(value, super.busy, () {
      super.busy = value;
    });
  }

  late final _$noticeAtom = Atom(
    name: '_SubscriptionStoreBase.notice',
    context: context,
  );

  @override
  PremiumNotice? get notice {
    _$noticeAtom.reportRead();
    return super.notice;
  }

  @override
  set notice(PremiumNotice? value) {
    _$noticeAtom.reportWrite(value, super.notice, () {
      super.notice = value;
    });
  }

  late final _$_refreshAsyncAction = AsyncAction(
    '_SubscriptionStoreBase._refresh',
    context: context,
  );

  @override
  Future<void> _refresh() {
    return _$_refreshAsyncAction.run(() => super._refresh());
  }

  late final _$loadPlansAsyncAction = AsyncAction(
    '_SubscriptionStoreBase.loadPlans',
    context: context,
  );

  @override
  Future<void> loadPlans() {
    return _$loadPlansAsyncAction.run(() => super.loadPlans());
  }

  late final _$buyAsyncAction = AsyncAction(
    '_SubscriptionStoreBase.buy',
    context: context,
  );

  @override
  Future<void> buy(PremiumPlan plan) {
    return _$buyAsyncAction.run(() => super.buy(plan));
  }

  late final _$restoreAsyncAction = AsyncAction(
    '_SubscriptionStoreBase.restore',
    context: context,
  );

  @override
  Future<void> restore() {
    return _$restoreAsyncAction.run(() => super.restore());
  }

  late final _$onPurchasesAsyncAction = AsyncAction(
    '_SubscriptionStoreBase.onPurchases',
    context: context,
  );

  @override
  Future<void> onPurchases(List<PurchaseDetails> purchases) {
    return _$onPurchasesAsyncAction.run(() => super.onPurchases(purchases));
  }

  late final _$_verifyAsyncAction = AsyncAction(
    '_SubscriptionStoreBase._verify',
    context: context,
  );

  @override
  Future<void> _verify(PurchaseDetails purchase, {required bool silent}) {
    return _$_verifyAsyncAction.run(
      () => super._verify(purchase, silent: silent),
    );
  }

  late final _$_SubscriptionStoreBaseActionController = ActionController(
    name: '_SubscriptionStoreBase',
    context: context,
  );

  @override
  void onAuth(AuthStatus auth) {
    final _$actionInfo = _$_SubscriptionStoreBaseActionController.startAction(
      name: '_SubscriptionStoreBase.onAuth',
    );
    try {
      return super.onAuth(auth);
    } finally {
      _$_SubscriptionStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _finish(PremiumNotice? result) {
    final _$actionInfo = _$_SubscriptionStoreBaseActionController.startAction(
      name: '_SubscriptionStoreBase._finish',
    );
    try {
      return super._finish(result);
    } finally {
      _$_SubscriptionStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearNotice() {
    final _$actionInfo = _$_SubscriptionStoreBaseActionController.startAction(
      name: '_SubscriptionStoreBase.clearNotice',
    );
    try {
      return super.clearNotice();
    } finally {
      _$_SubscriptionStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
status: ${status},
plans: ${plans},
plansLoading: ${plansLoading},
busy: ${busy},
notice: ${notice},
isPremium: ${isPremium}
    ''';
  }
}
