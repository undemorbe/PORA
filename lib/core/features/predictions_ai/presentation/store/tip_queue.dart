import 'dart:async';
import 'dart:collection';

import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/domain/usecase/generate_tips.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';

/// Запас советов дня: следующий показываем сразу, а новые подгружаем заранее.
class TipQueue {
  TipQueue({required this.generate, this.now = DateTime.now});

  final GenerateTipsUseCase generate;
  final DateTime Function() now;

  /// Осталось столько советов — пора просить новые.
  static const refillAt = 1;

  /// Дольше запас не храним: списки и аллергены могли измениться.
  static const maxAge = Duration(hours: 1);

  _Stock? _stock;

  /// Следующий совет. [loadContext] вызываем, только когда спрашиваем AI.
  Future<Either<Failure, String>> next({
    required List<String> topics,
    required String languageCode,
    required Future<AiContext> Function() loadContext,
  }) async {
    final settings = [languageCode, ...topics].join('\n');
    final current = _stock;
    final stock = current != null && current.settings == settings
        ? current
        : _stock = _Stock(settings);

    Future<Failure?> refill() => stock.loading ??= _load(
      stock,
      topics: topics,
      languageCode: languageCode,
      loadContext: loadContext,
    );

    stock.tips.removeWhere((tip) => now().difference(tip.at) > maxAge);
    if (stock.tips.isEmpty) {
      final failure = await refill();
      if (stock.tips.isEmpty) {
        return Left(failure ?? const ServerFailure('No tips left'));
      }
    }
    final tip = stock.tips.removeFirst();
    if (stock.tips.length <= refillAt) unawaited(refill());
    return Right(tip.text);
  }

  /// Забывает советы: они составлены для вошедшего пользователя.
  void clear() => _stock = null;

  /// Результат остаётся в своём [stock]: если запас уже сменился,
  /// опоздавшие советы никто не увидит.
  Future<Failure?> _load(
    _Stock stock, {
    required List<String> topics,
    required String languageCode,
    required Future<AiContext> Function() loadContext,
  }) async {
    final watch = Stopwatch()..start();
    Failure? failure;
    try {
      final result = await generate(
        topics: topics,
        languageCode: languageCode,
        context: await loadContext(),
      );
      if (result.isRight) {
        final at = now();
        stock.tips.addAll([
          for (final text in result.right) (text: text, at: at),
        ]);
      } else {
        failure = result.left;
      }
    } finally {
      stock.loading = null;
    }
    AnalyticsService.instance.logAiResponse(
      kind: 'tip',
      success: failure == null,
      latencyMs: watch.elapsedMilliseconds,
      error: failure?.runtimeType.toString(),
    );
    return failure;
  }
}

/// Советы для одного набора настроек (язык и темы).
class _Stock {
  _Stock(this.settings);

  final String settings;
  final tips = Queue<({String text, DateTime at})>();
  Future<Failure?>? loading;
}
