import 'package:equatable/equatable.dart';
import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';

/// Подписка и лимиты пользователя. Решение «есть ли Premium» принимает сервер.
class SubscriptionEntity extends Equatable {
  const SubscriptionEntity({
    required this.premium,
    required this.state,
    required this.autoRenewing,
    required this.listsUsed,
    required this.billingAccountId,
    this.provider,
    this.productId,
    this.expiresAt,
    this.listsLimit,
    this.plan,
    this.planName,
    this.weekMenu = true,
    this.insights = true,
    this.shared = false,
    this.aiBudgetLeft,
  });

  final bool premium;

  /// `none` / `active` / `grace_period` / `canceled` / `on_hold` / `paused` /
  /// `pending` / `expired`.
  final String state;
  final bool autoRenewing;
  final String? provider;
  final String? productId;
  final DateTime? expiresAt;

  final int listsUsed;

  /// `null` — списков может быть сколько угодно.
  final int? listsLimit;

  /// Код тарифа действующей подписки.
  final String? plan;

  /// Название тарифа действующей подписки.
  final String? planName;

  /// Права тарифа. Сервер старой версии их не присылает — тогда открыто всё.
  final bool weekMenu;
  final bool insights;

  /// Premium достался от участника семьи, который оплатил семейный тариф.
  final bool shared;

  /// Остаток месячного лимита AI в процентах; `null` — неизвестен.
  final int? aiBudgetLeft;

  /// Передаётся в Google Play: связывает покупку с аккаунтом Pora.
  final String billingAccountId;

  bool get canCreateList => listsLimit == null || listsUsed < listsLimit!;

  /// Есть ли Premium, а с [feature] — входит ли она в тариф.
  bool allows([PremiumFeature? feature]) =>
      premium &&
      switch (feature) {
        null => true,
        PremiumFeature.weekMenu => weekMenu,
        PremiumFeature.insights => insights,
      };

  bool get isFromGooglePlay => provider == 'google_play';

  /// Google не смог списать оплату — её можно исправить в Google Play.
  bool get hasPaymentProblem => state == 'grace_period' || state == 'on_hold';

  @override
  List<Object?> get props => [
    premium,
    state,
    autoRenewing,
    provider,
    productId,
    expiresAt,
    listsUsed,
    listsLimit,
    plan,
    planName,
    weekMenu,
    insights,
    shared,
    aiBudgetLeft,
    billingAccountId,
  ];
}
