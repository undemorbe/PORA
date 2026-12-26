import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/feedback/app_feedback.dart';
import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';

enum PoraSnackType { success, failure, info }

/// Короткое сообщение внизу экрана. Цвета — из `snackBarTheme`.
abstract final class PoraSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    PoraSnackType type = PoraSnackType.info,
  }) {
    switch (type) {
      case PoraSnackType.success:
        AppFeedback.instance.play(FeedbackCue.success);
      case PoraSnackType.failure:
        AppFeedback.instance.play(FeedbackCue.failure);
      case PoraSnackType.info:
        break;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(build(message: message, type: type));
  }

  /// Без показа — когда есть только ключ мессенджера.
  static SnackBar build({
    required String message,
    PoraSnackType type = PoraSnackType.info,
  }) {
    return SnackBar(
      behavior: SnackBarBehavior.floating,
      content: Row(
        children: [
          if (type == PoraSnackType.failure) ...[
            const Icon(PhosphorIconsFill.warningCircle, color: Colors.amber),
            const SizedBox(width: PoraSpacing.md),
          ],
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
