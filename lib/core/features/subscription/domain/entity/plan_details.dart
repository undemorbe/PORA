import 'package:pora/core/features/subscription/domain/entity/premium_feature.dart';

/// Что даёт тариф. Цену показывает Google Play, остальное знает сервер.
class PlanDetails {
  const PlanDetails({
    required this.code,
    required this.name,
    required this.playIds,
    required this.aiRequests,
    this.weekMenu = true,
    this.insights = true,
    this.members = 1,
  });

  final String code;
  final String name;

  /// Base plans Google Play, которые продают этот тариф.
  final List<String> playIds;

  /// На сколько запросов к AI в месяц примерно хватает тарифа.
  final int aiRequests;

  final bool weekMenu;
  final bool insights;

  /// Сколько человек пользуются тарифом вместе с владельцем.
  final int members;

  bool includes(PremiumFeature feature) => switch (feature) {
    PremiumFeature.weekMenu => weekMenu,
    PremiumFeature.insights => insights,
  };
}
