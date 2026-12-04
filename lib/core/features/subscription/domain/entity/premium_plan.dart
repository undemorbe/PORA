import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Тариф подписки из Google Play (base plan).
class PremiumPlan {
  const PremiumPlan({
    required this.id,
    required this.price,
    required this.priceMicros,
    required this.period,
    required this.product,
    this.trialPeriod,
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
}
