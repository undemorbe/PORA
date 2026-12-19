import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Одна подсказка: что подсветить и что о нём сказать.
class CoachMarkStep {
  const CoachMarkStep({
    required this.target,
    required this.title,
    required this.body,
  });

  final GlobalKey target;
  final String title;
  final String body;
}

/// Показывает подсказки поверх экрана по очереди. Шаги, чьей цели нет
/// на экране (не построена), пропускаются. `false` — показывать было нечего.
Future<bool> showCoachMarks(
  BuildContext context,
  List<CoachMarkStep> steps,
) async {
  final visible = steps.where((s) => _boxOf(s.target) != null).toList();
  if (visible.isEmpty) return false;
  await Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 200),
      reverseTransitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (_, _, _) => CoachMarks(steps: visible),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );
  return true;
}

RenderBox? _boxOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  return box is RenderBox && box.attached && box.hasSize ? box : null;
}

/// Затемнение с «окном» вокруг цели и карточка с текстом.
class CoachMarks extends StatefulWidget {
  const CoachMarks({super.key, required this.steps});

  final List<CoachMarkStep> steps;

  static const nextKey = ValueKey('coach-marks-next');
  static const skipKey = ValueKey('coach-marks-skip');

  @override
  State<CoachMarks> createState() => _CoachMarksState();
}

class _CoachMarksState extends State<CoachMarks> {
  static const _holePadding = 6.0;
  static const _gap = PoraSpacing.md;

  int _index = 0;
  Rect? _hole;

  bool get _isLast => _index == widget.steps.length - 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus(0));
  }

  /// Прокручивает цель в видимую зону и запоминает её прямоугольник.
  /// Цель пропала (список перестроился) — идём к следующей.
  Future<void> _focus(int index) async {
    if (index >= widget.steps.length) return _close();
    final target = widget.steps[index].target;
    final targetContext = target.currentContext;
    if (targetContext == null) return _focus(index + 1);
    await Scrollable.ensureVisible(
      targetContext,
      alignment: 0.3,
      duration: const Duration(milliseconds: 250),
    );
    if (!mounted) return;
    final box = _boxOf(target);
    if (box == null) return _focus(index + 1);
    final origin = box.localToGlobal(Offset.zero);
    setState(() {
      _index = index;
      _hole = (origin & box.size).inflate(_holePadding);
    });
  }

  void _next() => _isLast ? _close() : _focus(_index + 1);

  void _close() {
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hole = _hole;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Глотает тапы: экран под подсказкой не нажимается.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: CustomPaint(
                painter: _DimPainter(
                  hole: hole,
                  dim: Colors.black.withValues(alpha: 0.62),
                  ring: context.colors.primary,
                ),
              ),
            ),
          ),
          if (hole != null) _card(context, hole),
        ],
      ),
    );
  }

  /// Карточка там, где больше места: под целью или над ней.
  Widget _card(BuildContext context, Rect hole) {
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final below = height - hole.bottom >= hole.top;
    final space = below
        ? height - hole.bottom - _gap - media.padding.bottom - PoraSpacing.lg
        : hole.top - _gap - media.padding.top - PoraSpacing.lg;
    return Positioned(
      left: PoraSpacing.lg,
      right: PoraSpacing.lg,
      top: below ? hole.bottom + _gap : null,
      bottom: below ? null : height - hole.top + _gap,
      child: Align(
        alignment: below ? Alignment.topCenter : Alignment.bottomCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: space.clamp(120, height),
          ),
          child: _CoachCard(
            key: ValueKey(_index),
            step: widget.steps[_index],
            position: _index + 1,
            total: widget.steps.length,
            isLast: _isLast,
            onNext: _next,
            onSkip: _close,
          ),
        ),
      ),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    super.key,
    required this.step,
    required this.position,
    required this.total,
    required this.isLast,
    required this.onNext,
    required this.onSkip,
  });

  final CoachMarkStep step;
  final int position;
  final int total;
  final bool isLast;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: PoraRadii.card,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(PoraSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.title, style: PoraText.heading),
              const SizedBox(height: PoraSpacing.xs),
              Text(step.body, style: PoraText.subtitle),
              const SizedBox(height: PoraSpacing.md),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: PoraSpacing.sm,
                runSpacing: PoraSpacing.sm,
                children: [
                  Text(
                    l.hintsStep(position, total),
                    style: PoraText.caption.copyWith(color: c.textMuted),
                  ),
                  // Wrap, не Row: на узком экране и крупном шрифте кнопки
                  // переносятся, а не вылезают за карточку.
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: PoraSpacing.xs,
                    runSpacing: PoraSpacing.xs,
                    children: [
                      if (!isLast)
                        TextButton(
                          key: CoachMarks.skipKey,
                          onPressed: onSkip,
                          child: Text(l.hintsSkip),
                        ),
                      ElevatedButton(
                        key: CoachMarks.nextKey,
                        onPressed: onNext,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(isLast ? l.hintsDone : l.hintsNext),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DimPainter extends CustomPainter {
  const _DimPainter({
    required this.hole,
    required this.dim,
    required this.ring,
  });

  final Rect? hole;
  final Color dim;
  final Color ring;

  static const _radius = Radius.circular(16);

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    final hole = this.hole;
    if (hole == null) {
      canvas.drawPath(screen, Paint()..color = dim);
      return;
    }
    final window = RRect.fromRectAndRadius(hole, _radius);
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          screen,
          Path()..addRRect(window),
        ),
        Paint()..color = dim,
      )
      ..drawRRect(
        window,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_DimPainter old) =>
      old.hole != hole || old.dim != dim || old.ring != ring;
}
