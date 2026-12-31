import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/failure_action.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

enum PoraSnackType { success, failure, info }

/// Действие в снекбаре: «Повторить», «Отменить».
typedef PoraSnackAction = ({String label, VoidCallback onPressed});

/// Короткое сообщение внизу экрана. Единственный вид снекбара в приложении.
abstract final class PoraSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    PoraSnackType type = PoraSnackType.info,
    PoraSnackAction? action,
  }) {
    // Обычный снекбар рисует экран под шторкой: там его не видно.
    if (ModalRoute.of(context) is PopupRoute) {
      _playCue(type);
      _SheetSnack.show(context, message: message, type: type, action: action);
      return;
    }
    showOn(
      ScaffoldMessenger.of(context),
      message: message,
      type: type,
      action: action,
    );
  }

  /// Ошибка словами для человека. [title] — что не получилось; [onRetry]
  /// показывает «Повторить», если повтор может помочь.
  static void failure(
    BuildContext context,
    Failure failure, {
    String? title,
    VoidCallback? onRetry,
  }) => failureText(
    context,
    FailureText.of(context.l10n, failure, title: title),
    onRetry: onRetry,
  );

  static void failureText(
    BuildContext context,
    FailureText text, {
    VoidCallback? onRetry,
  }) => show(
    context,
    message: text.line(context.l10n),
    type: PoraSnackType.failure,
    action: failureAction(context, text, onRetry: onRetry),
  );

  /// Когда экран закроется раньше сообщения или есть только ключ мессенджера.
  static void showOn(
    ScaffoldMessengerState messenger, {
    required String message,
    PoraSnackType type = PoraSnackType.info,
    PoraSnackAction? action,
  }) {
    _playCue(type);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
          duration: _duration(type, action),
          content: _SnackCard(
            message: message,
            type: type,
            action: action,
            onClose: messenger.hideCurrentSnackBar,
          ),
        ),
      );
  }

  /// Ошибку с советом и кнопку за четыре секунды не успеть.
  static Duration _duration(PoraSnackType type, PoraSnackAction? action) =>
      type == PoraSnackType.failure || action != null
      ? const Duration(seconds: 7)
      : const Duration(seconds: 4);

  static void _playCue(PoraSnackType type) {
    switch (type) {
      case PoraSnackType.success:
        AppFeedback.instance.play(FeedbackCue.success);
      case PoraSnackType.failure:
        AppFeedback.instance.play(FeedbackCue.failure);
      case PoraSnackType.info:
        break;
    }
  }
}

/// Тот же снекбар поверх шторки или диалога.
class _SheetSnack extends StatefulWidget {
  const _SheetSnack({
    required this.message,
    required this.type,
    required this.action,
    required this.onGone,
  });

  static OverlayEntry? _current;

  static void show(
    BuildContext context, {
    required String message,
    required PoraSnackType type,
    PoraSnackAction? action,
  }) {
    _drop(_current);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _SheetSnack(
        message: message,
        type: type,
        action: action,
        onGone: () => _drop(entry),
      ),
    );
    _current = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  static void _drop(OverlayEntry? entry) {
    if (entry == null || entry != _current) return;
    _current = null;
    entry
      ..remove()
      ..dispose();
  }

  final String message;
  final PoraSnackType type;
  final PoraSnackAction? action;
  final VoidCallback onGone;

  @override
  State<_SheetSnack> createState() => _SheetSnackState();
}

class _SheetSnackState extends State<_SheetSnack> {
  late final Timer _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(PoraSnackbar._duration(widget.type, widget.action), _hide);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _hide() {
    if (!mounted) return;
    _timer.cancel();
    setState(() => _shown = false);
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: PoraSpacing.lg,
    right: PoraSpacing.lg,
    bottom:
        PoraSpacing.lg +
        MediaQuery.viewInsetsOf(context).bottom +
        MediaQuery.paddingOf(context).bottom,
    child: AnimatedOpacity(
      opacity: _shown ? 1 : 0,
      duration: PoraMotionSpec.fadeDuration,
      onEnd: () {
        if (!_shown) widget.onGone();
      },
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Material(
          type: MaterialType.transparency,
          child: _SnackCard(
            message: widget.message,
            type: widget.type,
            action: widget.action,
            onClose: _hide,
          ),
        ),
      ),
    ),
  );
}

class _SnackCard extends StatelessWidget {
  const _SnackCard({
    required this.message,
    required this.type,
    required this.onClose,
    this.action,
  });

  final String message;
  final PoraSnackType type;
  final PoraSnackAction? action;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // Фон — чернила темы, поэтому акценты берём из противоположной.
    final accents = Theme.of(context).brightness == Brightness.dark
        ? AppColors.light
        : AppColors.dark;
    final (icon, tint) = switch (type) {
      PoraSnackType.success => (PhosphorIconsFill.checkCircle, accents.primary),
      PoraSnackType.failure => (
        PhosphorIconsFill.warningCircle,
        accents.danger,
      ),
      PoraSnackType.info => (PhosphorIconsFill.info, c.inkInverse),
    };
    final action = this.action;
    return DecoratedBox(
      decoration: BoxDecoration(color: c.ink, borderRadius: PoraRadii.button),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          PoraSpacing.lg,
          PoraSpacing.md,
          PoraSpacing.lg,
          action == null ? PoraSpacing.md : PoraSpacing.xs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 22, color: tint),
                const SizedBox(width: PoraSpacing.md),
                Expanded(
                  child: Text(
                    message,
                    style: PoraText.subtitle.copyWith(color: c.inkInverse),
                  ),
                ),
              ],
            ),
            if (action != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: accents.primary,
                    minimumSize: const Size(48, 44),
                  ),
                  onPressed: () {
                    onClose();
                    action.onPressed();
                  },
                  child: Text(action.label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
