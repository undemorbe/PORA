import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pora/core/features/subscription/data/models/subscription_model.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_plan.dart';
import 'package:pora/core/features/subscription/presentation/store/subscription_store.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

import '../helpers/fake_subscription.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeSubscriptionRepository repo;
  late FakeBilling billing;
  late AuthState auth;
  late SubscriptionStore store;

  setUp(() async {
    repo = FakeSubscriptionRepository();
    billing = FakeBilling();
    auth = AuthState()..setAuthenticated();
    store = SubscriptionStore(repository: repo, billing: billing)..start(auth);
    await pumpEventQueue();
  });

  Future<void> emit(List<PurchaseDetails> purchases) async {
    billing.stream.add(purchases);
    await pumpEventQueue();
  }

  test('plans: trial preferred, prepaid and paid intro skipped', () {
    final plans = PremiumPlan.fromProducts(playProducts());

    expect(plans.map((p) => p.id), ['yearly', 'monthly']);
    expect(plans.first.trialPeriod, 'P1W');
    expect(plans.first.price, '1990 ₽');
    expect(plans.last.trialPeriod, isNull);
    expect(plans.last.period, 'P1M');
    expect(
      (plans.last.product as GooglePlayProductDetails).offerToken,
      'monthly-null',
    );
  });

  test('plans are described and ordered by the server', () async {
    billing.products = tierProducts();
    repo.plansResult = Right(tierDetails);
    await store.loadPlans();
    expect(store.plans.map((p) => p.id), ['solo', 'plus', 'family']);
    expect(store.plans.map((p) => p.details?.aiRequests), [180, 900, 2700]);
    expect(store.plans.map((p) => p.includesEverything), [false, true, true]);
  });

  test('plans are sold even if the server does not describe them', () async {
    await store.loadPlans();
    expect(store.plans.map((p) => p.id), ['yearly', 'monthly']);
    expect(store.plans.first.details, isNull);
  });

  test('purchase is tied to the account, verified and acknowledged', () async {
    await store.loadPlans();
    await store.buy(store.plans.first);
    expect(billing.bought.single.applicationUserName, 'acc-1');
    expect(store.busy, isTrue);

    await emit([purchase(PurchaseStatus.purchased)]);

    expect(repo.verified, ['token']);
    expect(store.isPremium, isTrue);
    expect(store.busy, isFalse);
    expect(store.notice, PremiumNotice.activated);
    expect(billing.completed, hasLength(1));
  });

  test('rejected purchase gives no Premium and is not acknowledged', () async {
    repo.verifyResult = Left(
      const ConflictFailure(code: ApiErrorCode.unknown, message: 'taken'),
    );
    await emit([purchase(PurchaseStatus.purchased)]);

    expect(store.isPremium, isFalse);
    expect(store.notice, PremiumNotice.otherAccount);
    expect(billing.completed, isEmpty);
  });

  test('pending payment and cancellation', () async {
    repo.verifyResult = Right(subscription(state: 'pending'));
    await emit([purchase(PurchaseStatus.pending)]);
    expect(store.notice, PremiumNotice.pending);
    expect(billing.completed, isEmpty);

    store.clearNotice();
    await emit([purchase(PurchaseStatus.canceled, token: '')]);
    expect(store.notice, isNull);
    expect(store.busy, isFalse);
  });

  test('missed purchase is found silently, offline check repeats', () async {
    // Проверка запускается сама, когда Premium нет.
    expect(billing.restored, 1);
    repo.verifyResult = Left(const NetworkFailure());
    await emit([purchase(PurchaseStatus.restored)]);
    expect(store.notice, isNull);

    await store.refresh();
    expect(billing.restored, 2);
    repo.verifyResult = Right(subscription(premium: true));
    await emit([purchase(PurchaseStatus.restored)]);
    expect(store.isPremium, isTrue);
    expect(store.notice, isNull);
  });

  test('manual restore reports the result', () async {
    await store.restore();
    await emit([]);
    expect(store.notice, PremiumNotice.nothingToRestore);
    expect(store.busy, isFalse);
  });

  test('already owned subscription is restored', () async {
    final before = billing.restored;
    await emit([
      purchase(
        PurchaseStatus.error,
        token: '',
        error: 'BillingResponse.itemAlreadyOwned',
      ),
    ]);
    expect(billing.restored, before + 1);
  });

  test('rights depend on the plan', () async {
    repo.statusResult = Right(
      subscription(premium: true, plan: 'Solo', weekMenu: false),
    );
    await store.refresh();
    expect(await store.hasPremium(), isTrue);
    expect(await store.hasPremium(PremiumFeature.weekMenu), isFalse);
    expect(await store.hasPremium(PremiumFeature.insights), isTrue);
  });

  test('server without plan rights does not lock anything', () {
    final status = SubscriptionModel.fromJson(const {
      'premium': true,
      'state': 'active',
      'auto-renewing': true,
      'lists-used': 1,
      'billing-account-id': 'acc-1',
    });
    expect(PremiumFeature.values.every(status.allows), isTrue);
    expect(status.shared, isFalse);
  });

  test('changing the plan replaces the current purchase', () async {
    billing.products = tierProducts();
    repo.plansResult = Right(tierDetails);
    repo.statusResult = Right(subscription(premium: true, plan: 'Solo'));
    await store.refresh();
    await store.loadPlans();
    final plus = store.plans[1];

    // Подписку оплатил другой аккаунт Google: вторую рядом не оформляем.
    await store.buy(plus);
    expect(billing.bought, isEmpty);
    expect(store.notice, PremiumNotice.otherGoogleAccount);
    expect(store.busy, isFalse);

    billing.past = [pastPurchase('old')];
    await store.buy(plus);
    final param = billing.bought.single as GooglePlayPurchaseParam;
    final old = param.changeSubscriptionParam!.oldPurchaseDetails;
    expect(old.verificationData.serverVerificationData, 'old');
    expect(param.applicationUserName, 'acc-1');
  });

  test('Premium granted by hand is not a purchase to replace', () async {
    repo.statusResult = Right(
      subscription(premium: true, plan: 'Solo', provider: 'manual'),
    );
    await store.refresh();
    await store.loadPlans();
    await store.buy(store.plans.first);
    final param = billing.bought.single as GooglePlayPurchaseParam;
    expect(param.changeSubscriptionParam, isNull);
  });

  test('list limit', () async {
    expect(await store.canCreateList(), isTrue);
    repo.statusResult = Right(subscription(used: 5));
    expect(await store.canCreateList(), isFalse);
    repo.statusResult = Right(subscription(premium: true, used: 40));
    expect(await store.canCreateList(), isTrue);
  });

  test('logout drops the subscription of the previous user', () async {
    repo.statusResult = Right(subscription(premium: true));
    await store.refresh();
    expect(store.isPremium, isTrue);

    // Ответ, запрошенный до выхода, новому пользователю не достаётся.
    final late = store.refresh();
    auth.setUnauthenticated();
    await late;
    await pumpEventQueue();

    expect(store.status, isNull);
    expect(repo.cleared, 1);

    await emit([purchase(PurchaseStatus.restored)]);
    expect(repo.verified, isEmpty);
  });

  test('answer for the previous user does not stay in the cache', () async {
    final hold = repo.hold = Completer<void>();
    final late = store.refresh();
    auth.setUnauthenticated();
    await pumpEventQueue();
    auth.setAuthenticated();
    await pumpEventQueue();
    expect(repo.cleared, 1);

    // Ответ прошлого пользователя пришёл уже при новом: без сети новый
    // не должен получить его Premium из кэша.
    repo.hold = null;
    hold.complete();
    await late;
    await pumpEventQueue();
    expect(repo.cleared, 2);
  });
}
