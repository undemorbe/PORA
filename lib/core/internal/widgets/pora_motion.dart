import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Зацикленные 3D-сценки, отрендеренные заранее.
enum PoraClip {
  loader,
  bag,
  error,
  offline,
  search,
  empty,
  done,
  bell,
  helper,
  premium;

  /// Сбой загрузки: без сети — выдернутый шнур, иначе — разбитое яйцо.
  static PoraClip failure({required bool online}) =>
      online ? PoraClip.error : PoraClip.offline;

  String get animated => 'assets/motion/$name.webp';

  /// Кадр для тех, кто отключил анимации в системе.
  String get still => 'assets/motion/${name}_still.webp';
}

/// 3D-сценка: мягко появляется, по тапу подпрыгивает.
class PoraMotion extends StatefulWidget {
  const PoraMotion(this.clip, {super.key, this.size = 168});

  final PoraClip clip;
  final double size;

  static const hopDuration = Duration(milliseconds: 620);

  @override
  State<PoraMotion> createState() => _PoraMotionState();
}

class _PoraMotionState extends State<PoraMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hop;

  @override
  void initState() {
    super.initState();
    _hop = AnimationController(vsync: this, duration: PoraMotion.hopDuration);
  }

  @override
  void dispose() {
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final clip = widget.clip;
    return GestureDetector(
      excludeFromSemantics: true,
      onTap: still ? null : () => _hop.forward(from: 0),
      child: AnimatedBuilder(
        animation: _hop,
        builder: (context, child) => Transform(
          alignment: Alignment.bottomCenter,
          transform: _hopTransform(_hop.value),
          child: child,
        ),
        child: Image.asset(
          still ? clip.still : clip.animated,
          width: widget.size,
          height: widget.size,
          excludeFromSemantics: true,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
          frameBuilder: (_, image, frame, synchronous) =>
              synchronous || still ? image : _Appear(frame != null, image),
        ),
      ),
    );
  }

  /// Присел, вытянулся в прыжке, сплющился на земле.
  Matrix4 _hopTransform(double t) {
    const crouch = 0.18, land = 0.78, depth = 0.12;
    var lift = 0.0;
    var squash = 0.0;
    if (t < crouch) {
      squash = math.sin(t / crouch * math.pi / 2) * depth;
    } else if (t < land) {
      final air = (t - crouch) / (land - crouch);
      lift = 4 * air * (1 - air) * widget.size * 0.16;
      squash = depth * math.cos(air * 2 * math.pi) * (1 - air * 0.3);
    } else if (t < 1) {
      final rest = (t - land) / (1 - land);
      squash = depth * 0.7 * math.cos(rest * math.pi * 1.5) * (1 - rest);
    }
    return Matrix4.translationValues(0, -lift, 0)
      ..scaleByDouble(1 + squash * 0.7, 1 - squash, 1, 1);
  }
}

/// Пока картинка декодируется — пусто, затем она подрастает на место.
class _Appear extends StatelessWidget {
  const _Appear(this.ready, this.child);

  final bool ready;
  final Widget child;

  static const _duration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: ready ? 1 : 0,
    duration: _duration,
    curve: Curves.easeOut,
    child: AnimatedScale(
      scale: ready ? 1 : 0.86,
      duration: _duration,
      curve: Curves.easeOutBack,
      child: child,
    ),
  );
}

/// Загрузка экрана или раздела. Короткое ожидание не мигает: сценка
/// проявляется, только если данные не пришли сразу.
class PoraLoader extends StatefulWidget {
  const PoraLoader({super.key, this.size = 120});

  final double size;

  @override
  State<PoraLoader> createState() => _PoraLoaderState();
}

class _PoraLoaderState extends State<PoraLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _opacity.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: FadeTransition(
      opacity: _opacity,
      child: PoraMotion(PoraClip.loader, size: widget.size),
    ),
  );
}
