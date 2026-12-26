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
}) async {
  if (_running.contains(tour)) return;
  final store = prefs ?? GetIt.I<HintTourPrefs>();
  _running.add(tour);
  try {
    if (await store.hasSeen(tour)) return;
    if (!context.mounted) return;
    await _pageSettled(context);
    if (!context.mounted) return;
    // Поверх экрана уже другой (пуш, диалог) — не перекрываем его.
    if (ModalRoute.of(context)?.isCurrent == false) return;
    if (await showCoachMarks(context, steps)) await store.markSeen(tour);
  } finally {
    _running.remove(tour);
  }
}

/// Ждёт конца перехода на экран: пока он едет, место целей ещё не то.
/// По кадрам, а не по статусу: убранный без анимации экран его не пришлёт.
Future<void> _pageSettled(BuildContext context) async {
  final animation = ModalRoute.of(context)?.animation;
  while (context.mounted && (animation?.isAnimating ?? false)) {
    await WidgetsBinding.instance.endOfFrame;
  }
}
