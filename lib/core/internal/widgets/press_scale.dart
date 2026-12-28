import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

/// Мягко сжимает [child], пока на нём палец, и пружинит обратно. В жестах не участвует, поэтому
/// оборачивает готовые кнопки; начало прокрутки отпускает.
class PressBounce extends StatefulWidget {
  const PressBounce({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
    this.duration = const Duration(milliseconds: 140),
  });

  final Widget child;
  final bool enabled;
  final double scale;
  final Duration duration;

  @override
  State<PressBounce> createState() => _PressBounceState();
}

class _PressBounceState extends State<PressBounce> {
  Offset? _origin;

  void _release() {
    if (_origin != null) setState(() => _origin = null);
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _origin != null;
    final active = widget.enabled && !MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (e) => setState(() => _origin = e.position),
      onPointerMove: (e) {
        final origin = _origin;
        if (origin != null && (e.position - origin).distance > kTouchSlop) {
          _release();
        }
      },
      onPointerUp: (_) => _release(),
      onPointerCancel: (_) => _release(),
      child: AnimatedScale(
        scale: active && pressed ? widget.scale : 1.0,
        duration: pressed ? widget.duration : PoraMotionSpec.springDuration,
        curve: pressed ? Curves.easeOut : PoraMotionSpec.spring,
        child: widget.child,
      ),
    );
  }
}

/// [PressBounce] со своим обработчиком тапа — для виджетов без кнопки внутри.
class PressScale extends StatelessWidget {
  const PressScale({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: PressBounce(enabled: onTap != null, child: child),
  );
}
