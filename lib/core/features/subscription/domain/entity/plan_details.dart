/// Что даёт тариф. Цену показывает Google Play, остальное знает сервер.
class PlanDetails {
  const PlanDetails({
    required this.code,
    required this.name,
    required this.playIds,
    required this.aiRequests,
  });

  final String code;
  final String name;

  /// Base plans Google Play, которые продают этот тариф.
  final List<String> playIds;

  /// На сколько запросов к AI в месяц примерно хватает тарифа.
  final int aiRequests;
}
