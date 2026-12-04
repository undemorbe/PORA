// Подмена AnalyticsService при сборке логики для сайта: события сайт шлёт сам.
class AnalyticsService {
  const AnalyticsService._();
  static const instance = AnalyticsService._();

  void logAiResponse({
    required String kind,
    required bool success,
    required int latencyMs,
    String? error,
  }) {}
}
