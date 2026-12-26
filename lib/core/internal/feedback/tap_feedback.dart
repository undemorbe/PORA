import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';

/// Отклик на нажатие любой кнопки под ним. Кнопку узнаёт по семантике
/// (`onTap`), поэтому виджетам не нужно звать отклик самим. Выключенные
/// кнопки, прокрутка и поля ввода молчат.
class TapFeedback extends StatefulWidget {
  const TapFeedback({super.key, required this.child, this.feedback});

  final Widget child;

  /// По умолчанию — [AppFeedback.instance].
  final AppFeedback? feedback;

  @override
  State<TapFeedback> createState() => _TapFeedbackState();
}

class _TapFeedbackState extends State<TapFeedback> {
  PointerDownEvent? _down;
  _Target? _target;

  void _onDown(PointerDownEvent event) {
    _down = event;
    final hit = HitTestResult();
    WidgetsBinding.instance.hitTestInView(hit, event.position, event.viewId);
    _target = _Target.find(hit);
  }

  void _onUp(PointerUpEvent event) {
    final down = _down;
    final target = _target;
    _down = null;
    _target = null;
    if (down == null || target == null || down.pointer != event.pointer) return;
    if ((event.position - down.position).distance > kTouchSlop) return;
    final held = event.timeStamp - down.timeStamp;
    if (target.hasLongPress && held >= kLongPressTimeout) return;
    (widget.feedback ?? AppFeedback.instance).tap();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _onDown,
    onPointerUp: _onUp,
    onPointerCancel: (_) => _down = null,
    child: widget.child,
  );
}

class _Target {
  const _Target({required this.hasLongPress});

  final bool hasLongPress;

  /// Самый глубокий нажимаемый элемент под пальцем.
  static _Target? find(HitTestResult hit) {
    for (final entry in hit.path) {
      switch (entry.target) {
        case RenderEditable():
          return null;
        case RenderSemanticsAnnotations(:final properties):
          // Поле ввода: тап по отступу ставит курсор.
          if (properties.currentValueLength != null) return null;
          if (properties.onTap != null) {
            return _Target(hasLongPress: properties.onLongPress != null);
          }
        case RenderSemanticsGestureHandler(onTap: _?, :final onLongPress):
          return _Target(hasLongPress: onLongPress != null);
      }
    }
    return null;
  }
}
