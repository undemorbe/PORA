import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:pora/core/features/subscription/domain/entity/plan_details.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';

/// Тариф подписки из Google Play (base plan).
class PremiumPlan {
  const PremiumPlan({
    required this.id,
    required this.price,
    required this.priceMicros,
    required this.period,
    required this.product,
    this.trialPeriod,
    this.details,
  });

  final String id;

  /// Цена с валютой, как её показывает Google Play.
  final String price;
  final int priceMicros;

  /// Период оплаты в ISO 8601: `P1M`, `P1Y`.
  final String period;

  /// Длина бесплатного периода (`P7D`), если он доступен пользователю.
  final String? trialPeriod;

  /// Что отправить в Google Play при покупке.
  final ProductDetails product;

  /// `null` — сервер не рассказал о тарифе: показываем только цену.
  final PlanDetails? details;

  bool get includesEverything =>
      PremiumFeature.values.every((f) => details?.includes(f) ?? true);

  /// Тариф Plus выделяем как самый популярный.
  bool get isPopular => (details?.code ?? id).toLowerCase() == 'plus';

  /// Google Play возвращает каждое предложение отдельным продуктом. Для
  /// тарифа берём предложение с бесплатным периодом, иначе — обычную цену.
  /// Предоплаченные тарифы и платные вводные цены не показываем: для них
  /// нужны другие условия на экране.
  static List<PremiumPlan> fromProducts(Iterable<ProductDetails> products) {
    final plans = <String, PremiumPlan>{};
    for (final product in products.whereType<GooglePlayProductDetails>()) {
      final index = product.subscriptionIndex;
      if (index == null) continue;
      final offer = product.productDetails.subscriptionOfferDetails![index];
      final phases = offer.pricingPhases;
      final regular = phases.last;
      if (regular.recurrenceMode != RecurrenceMode.infiniteRecurring) continue;
      final intro = phases.length > 1 ? phases.first : null;
      if (phases.length > 2 || (intro != null && intro.priceAmountMicros > 0)) {
        continue;
      }
      if (intro == null && plans.containsKey(offer.basePlanId)) continue;
      plans[offer.basePlanId] = PremiumPlan(
        id: offer.basePlanId,
        price: regular.formattedPrice,
        priceMicros: regular.priceAmountMicros,
        period: regular.billingPeriod,
        trialPeriod: intro?.billingPeriod,
        product: product,
      );
    }
    return plans.values.toList()
      ..sort((a, b) => b.priceMicros.compareTo(a.priceMicros));
  }

  /// Дополняет тарифы Google Play описанием с сервера и ставит в его порядке.
  /// Когда описания есть, тарифы без описания (снятые с продажи) не нужны.
  static List<PremiumPlan> describe(
    List<PremiumPlan> plans,
    List<PlanDetails> details,
  ) {
    final described = [
      for (final d in details)
        for (final plan in plans)
          if (d.playIds.contains(plan.id)) plan._withDetails(d),
    ];
    return described.isEmpty ? plans : described;
  }

  PremiumPlan _withDetails(PlanDetails details) => PremiumPlan(
    id: id,
    price: price,
    priceMicros: priceMicros,
    period: period,
    trialPeriod: trialPeriod,
    product: product,
    details: details,
  );
}
