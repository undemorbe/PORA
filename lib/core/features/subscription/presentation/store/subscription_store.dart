import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_plan.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
import 'package:pora/core/features/subscription/domain/repository/subscription_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/network/single_flight.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

part 'subscription_store.g.dart';

/// Подписка в Google Play Console; тарифы — её base plans.
const premiumProductId = 'pora_premium';

/// Что сообщить пользователю после покупки или восстановления.
enum PremiumNotice {
  activated,
  pending,

  /// Оплата прошла, но сервер недоступен: Premium включится сам.
  delayed,

  /// Покупка уже привязана к другому аккаунту Pora.
  otherAccount,
  nothingToRestore,

  /// Действующую подписку оплатили с другого аккаунта Google.
  otherGoogleAccount,
  failed,
}

class SubscriptionStore = _SubscriptionStoreBase with _$SubscriptionStore;

/// Подписка текущего пользователя. Живёт весь запуск приложения: Google Play
/// может сообщить о покупке в любой момент.
abstract class _SubscriptionStoreBase with Store {
  _SubscriptionStoreBase({required this.repository, required this.billing});

  final SubscriptionRepository repository;

  /// `null` — на этой платформе покупки нет.
  final InAppPurchase? billing;

  final _refreshFlight = SingleFlight<void>();

  // Подписки живут весь lifecycle приложения (singleton не диспоузится).
  // ignore: cancel_subscriptions
  StreamSubscription<AuthStatus>? _authSub;
  // ignore: cancel_subscriptions
  StreamSubscription<List<PurchaseDetails>>? _purchasesSub;
  AppLifecycleListener? _lifecycle;

  /// Меняется при выходе: ответы прошлого пользователя отбрасываются.
  int _session = 0;
  bool _signedIn = false;

  /// Покупки этого пользователя уже сверены с Google Play.
  bool _purchasesChecked = false;
  bool _restoring = false;

  @observable
  SubscriptionEntity? status;

  @observable
  List<PremiumPlan> plans = const [];

  @observable
  bool plansLoading = false;

  /// Идёт покупка или восстановление.
  @observable
  bool busy = false;

  @observable
  PremiumNotice? notice;

  @computed
  bool get isPremium => status?.premium ?? false;

  void start(AuthState auth) {
    _purchasesSub ??= billing?.purchaseStream.listen(
      onPurchases,
      onError: (Object e, StackTrace s) =>
          Logger.talker.warning('Purchase stream failed', e, s),
    );
    _authSub ??= auth.stream.listen(onAuth);
    _lifecycle ??= AppLifecycleListener(
      onResume: () {
        if (_signedIn) unawaited(refresh());
      },
    );
    onAuth(auth.status);
  }

  @action
  void onAuth(AuthStatus auth) {
    final signedIn = auth == AuthStatus.authenticated;
    if (signedIn == _signedIn) return;
    _signedIn = signedIn;
    if (signedIn) {
      unawaited(refresh());
      return;
    }
    _session++;
    _purchasesChecked = false;
    _restoring = false;
    status = null;
    busy = false;
    notice = null;
    unawaited(repository.clearCache());
  }

  Future<void> refresh() => _refreshFlight.run(_refresh);

  @action
  Future<void> _refresh() async {
    final session = _session;
    final res = await repository.getStatus();
    if (session != _session) {
      // Пока ждали ответ, пользователь вышел. Репозиторий уже положил ответ
      // в кэш — без сети следующий пользователь получил бы чужой Premium.
      await repository.clearCache();
      if (_signedIn) await _refresh();
      return;
    }
    if (res.isRight) status = res.right;
    if (status != null && !isPremium) await _checkPurchases();
  }

  /// Есть ли Premium (и входит ли в тариф [feature]); если состояние ещё не
  /// загружено — загружает.
  Future<bool> hasPremium([PremiumFeature? feature]) async {
    if (status == null) await refresh();
    return status?.allows(feature) ?? false;
  }

  /// Можно ли создать ещё один список. Без связи с сервером не мешаем:
  /// последнее слово всё равно за ним.
  Future<bool> canCreateList() async {
    if (isPremium) return true;
    await refresh();
    return status?.canCreateList ?? true;
  }

  @action
  Future<void> loadPlans() async {
    final billing = this.billing;
    if (billing == null || plansLoading) return;
    plansLoading = true;
    try {
      if (await billing.isAvailable()) {
        final (response, details) = await (
          billing.queryProductDetails({premiumProductId}),
          repository.getPlans(),
        ).wait;
        plans = PremiumPlan.describe(
          PremiumPlan.fromProducts(response.productDetails),
          details.isRight ? details.right : const [],
        );
      }
    } catch (e, s) {
      Logger.talker.warning('Premium plans failed to load', e, s);
    } finally {
      plansLoading = false;
    }
  }

  @action
  Future<void> buy(PremiumPlan plan) async {
    if (busy || billing == null) return;
    busy = true;
    notice = null;
    try {
      if (status == null) await refresh();
      final current = status;
      ChangeSubscriptionParam? change;
      if (current != null && current.premium && current.isFromGooglePlay) {
        final old = await _currentPurchase();
        // Без старой покупки Google оформил бы вторую подписку рядом с первой.
        if (old == null) return _finish(PremiumNotice.otherGoogleAccount);
        change = ChangeSubscriptionParam(
          oldPurchaseDetails: old,
          replacementMode: ReplacementMode.withTimeProration,
        );
      }
      final started =
          current != null &&
          await billing!.buyNonConsumable(
            purchaseParam: GooglePlayPurchaseParam(
              productDetails: plan.product,
              applicationUserName: current.billingAccountId,
              changeSubscriptionParam: change,
            ),
          );
      // Результат придёт в [onPurchases].
      if (!started) _finish(PremiumNotice.failed);
    } catch (e, s) {
      Logger.talker.warning('Purchase failed to start', e, s);
      _finish(PremiumNotice.failed);
    }
  }

  /// Действующая подписка в Google Play на этом устройстве.
  Future<GooglePlayPurchaseDetails?> _currentPurchase() async {
    final response = await billing!
        .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
        .queryPastPurchases();
    if (response.error != null) throw response.error!;
    return response.pastPurchases
        .where((p) => p.productID == premiumProductId)
        .firstOrNull;
  }

  @action
  Future<void> restore() async {
    if (_restoring || billing == null) return;
    busy = true;
    notice = null;
    _restoring = true;
    try {
      await billing!.restorePurchases();
    } catch (e, s) {
      Logger.talker.warning('Purchases failed to restore', e, s);
      _restoring = false;
      _finish(PremiumNotice.failed);
    }
  }

  /// Подхватывает покупку, о которой сервер не узнал: приложение закрылось
  /// сразу после оплаты, подписку купили на другом устройстве.
  Future<void> _checkPurchases() async {
    if (_purchasesChecked || billing == null) return;
    _purchasesChecked = true;
    try {
      if (await billing!.isAvailable()) await billing!.restorePurchases();
    } catch (e, s) {
      _purchasesChecked = false;
      Logger.talker.warning('Purchases check failed', e, s);
    }
  }

  @action
  Future<void> onPurchases(List<PurchaseDetails> purchases) async {
    final restoring = _restoring;
    _restoring = false;
    if (purchases.isEmpty && restoring) {
      _finish(PremiumNotice.nothingToRestore);
    }
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.canceled:
          _finish(null);
        case PurchaseStatus.error:
          if (purchase.error?.message.contains('itemAlreadyOwned') ?? false) {
            await restore();
          } else {
            _finish(PremiumNotice.failed);
          }
        case PurchaseStatus.restored:
          await _verify(purchase, silent: !restoring);
        case PurchaseStatus.pending:
        case PurchaseStatus.purchased:
          await _verify(purchase, silent: false);
      }
    }
  }

  @action
  Future<void> _verify(PurchaseDetails purchase, {required bool silent}) async {
    final token = purchase.verificationData.serverVerificationData;
    // До входа владелец неизвестен: покупку найдёт _checkPurchases.
    if (!_signedIn || token.isEmpty) {
      if (!silent) _finish(PremiumNotice.failed);
      return;
    }
    final session = _session;
    final res = await repository.verifyPurchase(token);
    if (session != _session) return;

    final PremiumNotice result;
    if (res.isLeft) {
      final failure = res.left;
      if (failure.isConnectivity) _purchasesChecked = false;
      result = switch (failure) {
        ConflictFailure() => PremiumNotice.otherAccount,
        _ when failure.isConnectivity => PremiumNotice.delayed,
        _ => PremiumNotice.failed,
      };
    } else {
      status = res.right;
      result = isPremium
          ? PremiumNotice.activated
          : status!.state == 'pending'
          ? PremiumNotice.pending
          : PremiumNotice.nothingToRestore;
      if (isPremium) await _complete(purchase);
    }
    if (!silent) _finish(result);
  }

  /// Покупку подтверждает сервер; здесь — запасной путь: без подтверждения
  /// Google вернёт деньги через три дня.
  Future<void> _complete(PurchaseDetails purchase) async {
    try {
      await billing?.completePurchase(purchase);
    } catch (e, s) {
      Logger.talker.warning('Purchase was not acknowledged', e, s);
    }
  }

  @action
  void _finish(PremiumNotice? result) {
    busy = false;
    notice = result;
  }

  @action
  void clearNotice() => notice = null;
}
