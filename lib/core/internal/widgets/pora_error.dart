import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/network/connectivity/connectivity_store.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/failure_action.dart';
import 'package:pora/core/internal/widgets/pora_message.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';
import 'package:pora/core/internal/widgets/soft_motion.dart';

/// Ошибка внутри экрана: что случилось, что делать и кнопка, если она поможет.
class PoraErrorCard extends StatelessWidget {
  const PoraErrorCard(this.text, {super.key, this.onRetry, this.retryLabel});

  final FailureText text;
  final VoidCallback? onRetry;

  /// Вместо «Повторить», если действие называется иначе («Продолжить»).
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final action = failureAction(context, text, onRetry: onRetry);
    final label = text.canRetry ? retryLabel : null;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          PoraSpacing.lg,
          PoraSpacing.lg,
          PoraSpacing.lg,
          action == null ? PoraSpacing.lg : PoraSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: PoraRadii.card,
          border: Border.all(color: c.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(PhosphorIconsFill.warningCircle, size: 22, color: c.danger),
            const SizedBox(width: PoraSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text.title, style: PoraText.itemTitle),
                  if (text.hint case final hint?) ...[
                    const SizedBox(height: PoraSpacing.xs),
                    Text(
                      hint,
                      style: PoraText.subtitle.copyWith(color: c.textMuted),
                    ),
                  ],
                  if (action != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(48, 48),
                        alignment: AlignmentDirectional.centerStart,
                      ),
                      onPressed: action.onPressed,
                      child: Text(label ?? action.label),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [PoraErrorCard], который появляется и уходит без скачка вёрстки.
class PoraErrorSlot extends StatelessWidget {
  const PoraErrorSlot(
    this.text, {
    super.key,
    this.onRetry,
    this.retryLabel,
    this.padding = EdgeInsets.zero,
  });

  final FailureText? text;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    return SoftSize(
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: padding,
              child: PoraErrorCard(
                text,
                onRetry: onRetry,
                retryLabel: retryLabel,
              ),
            ),
    );
  }
}

/// Экран не загрузился: картинка, причина и повтор.
class PoraFailureMessage extends StatelessWidget {
  const PoraFailureMessage(this.failure, {super.key, this.title, this.onRetry});

  final Failure failure;
  final String? title;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final text = FailureText.of(context.l10n, failure, title: title);
    final action = failureAction(context, text, onRetry: onRetry);
    final offline =
        failure is NetworkFailure ||
        failure is CacheMissFailure ||
        (GetIt.I.isRegistered<ConnectivityStore>() &&
            !GetIt.I<ConnectivityStore>().online);
    return PoraMessage(
      clip: PoraClip.failure(online: !offline),
      title: text.title,
      subtitle: text.hint,
      actionLabel: action?.label,
      onAction: action?.onPressed,
    );
  }
}
