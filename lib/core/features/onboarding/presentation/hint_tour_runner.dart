import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/onboarding/data/prefs/hint_tour_prefs.dart';
import 'package:pora/core/features/onboarding/domain/hint_tour.dart';
import 'package:pora/core/features/onboarding/presentation/widgets/coach_marks.dart';

/// Туры, открытые прямо сейчас: повторная загрузка экрана не наложит второй.
final _running = <HintTour>{};

/// Показывает [tour] один раз. Если ни одной цели нет на экране, тур
/// не засчитывается и покажется при следующем открытии.
Future<void> runHintTour(
  BuildContext context,
  HintTour tour,
  List<CoachMarkStep> steps, {
  HintTourPrefs? prefs,
}) => runHintTours(context, {tour: steps}, prefs: prefs);

/// Несколько туров одного экрана подряд, без уже просмотренных: новую
/// подсказку увидит и тот, кто остальные смотрел раньше.
Future<void> runHintTours(
  BuildContext context,
  Map<HintTour, List<CoachMarkStep>> tours, {
  HintTourPrefs? prefs,
}) async {
  if (tours.keys.any(_running.contains)) return;
  final store = prefs ?? GetIt.I<HintTourPrefs>();
  _running.addAll(tours.keys);
  try {
    final unseen = [
      for (final tour in tours.keys)
        if (!await store.hasSeen(tour)) tour,
    ];
    if (unseen.isEmpty || !context.mounted) return;
    await _pageSettled(context);
    if (!context.mounted || !_isOnTop(context)) return;
    final shown = [
      for (final tour in unseen)
        if (tours[tour]!.any((step) => step.hasTarget)) tour,
    ];
    final steps = [for (final tour in shown) ...tours[tour]!];
    if (!await showCoachMarks(context, steps)) return;
    for (final tour in shown) {
      await store.markSeen(tour);
    }
  } finally {
    _running.removeAll(tours.keys);
  }
}

/// Поверх экрана нет другого (пуш, диалог) — в том числе поверх вкладок,
/// внутри которых он открыт.
bool _isOnTop(BuildContext context) {
  var route = ModalRoute.of(context);
  while (route != null) {
    if (!route.isCurrent) return false;
    final navigator = route.navigator?.context;
    route = navigator == null ? null : ModalRoute.of(navigator);
  }
  return true;
}

/// Ждёт конца перехода на экран: пока он едет, место целей ещё не то.
/// По кадрам, а не по статусу: убранный без анимации экран его не пришлёт.
Future<void> _pageSettled(BuildContext context) async {
  final animation = ModalRoute.of(context)?.animation;
  while (context.mounted && (animation?.isAnimating ?? false)) {
    await WidgetsBinding.instance.endOfFrame;
  }
}
