import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pora/core/features/subscription/data/models/plan_details_model.dart';
import 'package:pora/core/features/subscription/data/models/subscription_model.dart';
import 'package:pora/core/features/subscription/domain/entity/plan_details.dart';
import 'package:pora/core/features/subscription/domain/entity/subscription.dart';
import 'package:pora/core/features/subscription/domain/repository/subscription_repository.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Ответ `GET /subscription` в формате Go-бэкенда.
SubscriptionModel subscription({
  bool premium = false,
  String? state,
  int used = 2,
  bool autoRenewing = true,
  String? plan,
  bool weekMenu = true,
  bool insights = true,
  String provider = 'google_play',
  int? aiLeft,
}) => SubscriptionModel.fromJson({
  'premium': premium,
  'state': state ?? (premium ? 'active' : 'none'),
  if (premium) 'provider': provider,
  if (premium && provider == 'google_play') 'product-id': 'pora_premium',
  if (premium) 'expires-at': '2027-01-15T12:00:00Z',
  'auto-renewing': premium && autoRenewing,
  'plan': ?plan?.toLowerCase(),
  'plan-name': ?plan,
  'week-menu': premium && weekMenu,
  'insights': premium && insights,
  'shared': provider == 'family',
  'ai-budget-left': ?aiLeft,
  'lists-used': used,
  'lists-limit': premium ? null : 5,
  'billing-account-id': 'acc-1',
});

class FakeSubscriptionRepository implements SubscriptionRepository {
  Either<Failure, SubscriptionEntity> statusResult = Right(subscription());
  Either<Failure, SubscriptionEntity> verifyResult = Right(
    subscription(premium: true),
  );
  Either<Failure, List<PlanDetails>> plansResult = Left(const NetworkFailure());
  final verified = <String>[];
  int cleared = 0;

  /// Пока не завершён, `getStatus` не отвечает.
  Completer<void>? hold;

  @override
  Future<Either<Failure, SubscriptionEntity>> getStatus() async {
    // Без hold отвечает так же быстро, как раньше: порядок событий в
    // остальных тестах не меняется.
    final hold = this.hold;
    if (hold != null) await hold.future;
    return statusResult;
  }

  @override
  Future<Either<Failure, SubscriptionEntity>> verifyPurchase(
    String token,
  ) async {
    verified.add(token);
    return verifyResult;
  }

  @override
  Future<Either<Failure, List<PlanDetails>>> getPlans() async => plansResult;

  @override
  Future<void> clearCache() async => cleared++;
}

class FakeBilling implements InAppPurchase {
  // ignore: close_sinks
  final stream = StreamController<List<PurchaseDetails>>.broadcast();
  List<ProductDetails> products = playProducts();
  final bought = <PurchaseParam>[];
  final completed = <PurchaseDetails>[];
  int restored = 0;

  /// Что этот аккаунт Google купил раньше.
  List<GooglePlayPurchaseDetails> past = [];

  @override
  Stream<List<PurchaseDetails>> get purchaseStream => stream.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<ProductDetailsResponse> queryProductDetails(Set<String> ids) async =>
      ProductDetailsResponse(productDetails: products, notFoundIDs: const []);

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    bought.add(purchaseParam);
    return true;
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async =>
      restored++;

  @override
  Future<void> completePurchase(PurchaseDetails purchase) async =>
      completed.add(purchase);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #getPlatformAddition
      ? _FakeAndroidAddition(past)
      : super.noSuchMethod(invocation);
}

class _FakeAndroidAddition implements InAppPurchaseAndroidPlatformAddition {
  _FakeAndroidAddition(this.past);

  final List<GooglePlayPurchaseDetails> past;

  @override
  Future<QueryPurchaseDetailsResponse> queryPastPurchases({
    String? applicationUserName,
  }) async => QueryPurchaseDetailsResponse(pastPurchases: past);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Действующая подписка в Google Play.
GooglePlayPurchaseDetails pastPurchase(String token) =>
    GooglePlayPurchaseDetails(
      productID: 'pora_premium',
      status: PurchaseStatus.purchased,
      transactionDate: null,
      verificationData: PurchaseVerificationData(
        localVerificationData: '',
        serverVerificationData: token,
        source: 'google_play',
      ),
      billingClientPurchase: PurchaseWrapper(
        orderId: 'order',
        packageName: 'com.boris.pora',
        purchaseTime: 0,
        purchaseToken: token,
        signature: '',
        products: const ['pora_premium'],
        isAutoRenewing: true,
        originalJson: '',
        isAcknowledged: true,
        purchaseState: PurchaseStateWrapper.purchased,
      ),
    );

PurchaseDetails purchase(
  PurchaseStatus status, {
  String token = 'token',
  String? error,
}) =>
    PurchaseDetails(
        productID: 'pora_premium',
        status: status,
        transactionDate: null,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: token,
          source: 'google_play',
        ),
      )
      ..error = error == null
          ? null
          : IAPError(
              source: 'google_play',
              code: 'purchase_error',
              message: error,
            );

PricingPhaseWrapper _phase(
  String period,
  int micros, {
  RecurrenceMode mode = RecurrenceMode.infiniteRecurring,
}) => PricingPhaseWrapper(
  billingCycleCount: 0,
  billingPeriod: period,
  formattedPrice: '${micros ~/ 1000000} ₽',
  priceAmountMicros: micros,
  priceCurrencyCode: 'RUB',
  recurrenceMode: mode,
);

SubscriptionOfferDetailsWrapper _offer(
  String plan,
  List<PricingPhaseWrapper> phases, {
  String? offer,
}) => SubscriptionOfferDetailsWrapper(
  basePlanId: plan,
  offerId: offer,
  offerTags: const [],
  offerIdToken: '$plan-$offer',
  pricingPhases: phases,
);

/// Ответ `GET /subscription/plans`.
final tierDetails = PlanDetailsListModel.fromJson({
  'plans': [
    for (final (code, name, requests, full, members) in [
      ('solo', 'Solo', 180, false, 1),
      ('plus', 'Plus', 900, true, 1),
      ('family', 'Family', 2700, true, 6),
    ])
      {
        'code': code,
        'name': name,
        'play-ids': [code],
        'ai-requests': requests,
        'week-menu': full,
        'insights': full,
        'members': members,
      },
  ],
}).plans;

/// Три тарифа и старый, снятый с продажи.
List<ProductDetails> tierProducts({String? plusTrial}) =>
    GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(
        description: '',
        name: 'Pora Premium',
        title: 'Pora Premium',
        productId: 'pora_premium',
        productType: ProductType.subs,
        subscriptionOfferDetails: [
          _offer('family', [_phase('P1M', 599000000)]),
          _offer('monthly', [_phase('P1M', 299000000)]),
          _offer('solo', [_phase('P1M', 199000000)]),
          _offer('plus', [_phase('P1M', 399000000)]),
          if (plusTrial != null)
            _offer('plus', [
              _phase(plusTrial, 0, mode: RecurrenceMode.finiteRecurring),
              _phase('P1M', 399000000),
            ], offer: 'plus-trial'),
        ],
      ),
    );

/// Месячный и годовой тарифы; у годового есть бесплатная неделя.
List<ProductDetails> playProducts() =>
    GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(
        description: '',
        name: 'Pora Premium',
        title: 'Pora Premium',
        productId: 'pora_premium',
        productType: ProductType.subs,
        subscriptionOfferDetails: [
          _offer('monthly', [_phase('P1M', 299000000)]),
          _offer('monthly', [
            _phase('P1M', 99000000, mode: RecurrenceMode.finiteRecurring),
            _phase('P1M', 299000000),
          ], offer: 'intro'),
          _offer('yearly', [
            _phase('P1W', 0, mode: RecurrenceMode.finiteRecurring),
            _phase('P1Y', 1990000000),
          ], offer: 'trial'),
          _offer('yearly', [_phase('P1Y', 1990000000)]),
          _offer('prepaid', [
            _phase('P1M', 350000000, mode: RecurrenceMode.nonRecurring),
          ]),
        ],
      ),
    );
