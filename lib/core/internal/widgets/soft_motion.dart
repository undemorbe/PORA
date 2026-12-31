import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Отскок пружины: немного перелетает цель и возвращается.
class SpringCurve extends Curve {
  const SpringCurve({this.damping = 6, this.swings = 1.25});

  /// Чем больше, тем слабее отскок.
  final double damping;

  /// Полных колебаний за время анимации.
  final double swings;

  @override
  double transformInternal(double t) {
    final wave = math.cos(2 * math.pi * swings * t);
    // Множитель (1 - t) гасит остаток, чтобы конец был ровно в цели.
    return 1 - math.exp(-damping * t) * wave * (1 - t);
  }
}

abstract final class PoraMotionSpec {
  /// Отпускание кнопок и плиток.
  static const spring = SpringCurve();
  static const springDuration = Duration(milliseconds: 420);

  /// Изменение размера: без перелёта, иначе соседи дрожат.
  static const size = Curves.easeOutCubic;
  static const sizeDuration = Duration(milliseconds: 280);

  static const fadeDuration = Duration(milliseconds: 220);
}

/// Плавно меняет высоту, когда содержимое появляется, исчезает или растёт.
class SoftSize extends StatelessWidget {
  const SoftSize({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSize(
      duration: PoraMotionSpec.sizeDuration,
      curve: PoraMotionSpec.size,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

/// Проявляет сливер при первой сборке. Новый [key] — новое появление.
class SoftSliver extends StatelessWidget {
  const SoftSliver({super.key, required this.sliver});

  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: still ? 1 : 0, end: 1),
      duration: PoraMotionSpec.fadeDuration,
      curve: Curves.easeOut,
      builder: (_, opacity, child) =>
          SliverOpacity(opacity: opacity, sliver: child),
      child: sliver,
    );
  }
}
