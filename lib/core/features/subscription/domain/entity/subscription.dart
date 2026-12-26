import 'package:equatable/equatable.dart';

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
    this.planName,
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

  /// Название тарифа действующей подписки.
  final String? planName;

  /// Остаток месячного лимита AI в процентах; `null` — неизвестен.
  final int? aiBudgetLeft;

  /// Передаётся в Google Play: связывает покупку с аккаунтом Pora.
  final String billingAccountId;

  bool get canCreateList => listsLimit == null || listsUsed < listsLimit!;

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
    planName,
    aiBudgetLeft,
    billingAccountId,
  ];
}
