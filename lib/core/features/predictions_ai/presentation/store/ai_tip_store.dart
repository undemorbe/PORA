import 'dart:math' as math;

import 'package:mobx/mobx.dart';
import 'package:pora/core/features/predictions_ai/domain/prompt/ai_context.dart';
import 'package:pora/core/features/predictions_ai/presentation/store/tip_queue.dart';
import 'package:pora/core/internal/analytics/analytics_service.dart';

part 'ai_tip_store.g.dart';

class AiTipStore = _AiTipStoreBase with _$AiTipStore;

abstract class _AiTipStoreBase with Store {
  _AiTipStoreBase({required this.queue});
  final TipQueue queue;

  @observable
  String? tip;

  @observable
  bool isLoading = true;

  @observable
  bool fromFallback = false;

  final math.Random _random = math.Random();
  int? _lastFallbackIndex;

  @action
  Future<void> load({
    required List<String> topics,
    required String languageCode,
    required List<String> fallbackList,
    required Future<AiContext> Function() loadContext,
  }) async {
    isLoading = true;
    final res = await queue.next(
      topics: topics,
      languageCode: languageCode,
      loadContext: loadContext,
    );
    if (res.isRight) {
      tip = res.right;
      fromFallback = false;
    } else {
      _applyFallback(fallbackList);
    }
    AnalyticsService.instance.logTipGenerated(fromFallback: fromFallback);
    isLoading = false;
  }

  void _applyFallback(List<String> fallbackList) {
    if (fallbackList.isEmpty) {
      tip = '';
      return;
    }
    var i = _random.nextInt(fallbackList.length);
    if (fallbackList.length > 1 && i == _lastFallbackIndex) {
      i =
          (i + 1 + _random.nextInt(fallbackList.length - 1)) %
          fallbackList.length;
    }
    _lastFallbackIndex = i;
    tip = fallbackList[i];
    fromFallback = true;
  }
}
