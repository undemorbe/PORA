import 'package:pora/core/internal/widgets/pora_error.dart';
import 'package:pora/core/internal/errors/failure_text.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/settings/domain/entity/feedback_kind.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_buttons.dart';
import 'package:pora/core/internal/widgets/pora_snackbar.dart';

/// Открывает модальный лист обратной связи (проблема / идея / другое).
/// [onSend] возвращает `null` при успешной отправке — лист сам закроется
/// и покажет подтверждение; ошибку лист покажет у себя, текст не пропадёт.
Future<void> showSupportMessageSheet(
  BuildContext context, {
  required Future<Failure?> Function(FeedbackKind kind, String text) onSend,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SupportMessageSheet(onSend: onSend),
  );
}

class _SupportMessageSheet extends StatefulWidget {
  const _SupportMessageSheet({required this.onSend});

  final Future<Failure?> Function(FeedbackKind kind, String text) onSend;

  @override
  State<_SupportMessageSheet> createState() => _SupportMessageSheetState();
}

class _SupportMessageSheetState extends State<_SupportMessageSheet> {
  final _controller = TextEditingController();
  bool _sending = false;
  bool _hasText = false;
  Failure? _failure;
  FeedbackKind _kind = FeedbackKind.problem;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final has = _controller.text.trim().isNotEmpty;
      if (has != _hasText) setState(() => _hasText = has);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    final l = context.l10n;
    if (text.isEmpty) {
      PoraSnackbar.show(context, message: l.supportEmptyError);
      return;
    }
    setState(() {
      _sending = true;
      _failure = null;
    });
    final failure = await widget.onSend(_kind, text);
    if (!mounted) return;
    setState(() {
      _sending = false;
      _failure = failure;
    });
    if (failure != null) return;
    Navigator.of(context).pop();
    PoraSnackbar.show(
      context,
      message: l.supportSent,
      type: PoraSnackType.success,
    );
  }

  String _label(FeedbackKind kind) {
    final l = context.l10n;
    return switch (kind) {
      FeedbackKind.problem => l.feedbackKindProblem,
      FeedbackKind.idea => l.feedbackKindIdea,
      FeedbackKind.other => l.feedbackKindOther,
    };
  }

  String _hint(FeedbackKind kind) {
    final l = context.l10n;
    return switch (kind) {
      FeedbackKind.problem => l.feedbackHintProblem,
      FeedbackKind.idea => l.feedbackHintIdea,
      FeedbackKind.other => l.supportSheetHint,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.colors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: PoraRadii.cardR),
        ),
        padding: const EdgeInsets.fromLTRB(
          PoraSpacing.lg,
          PoraSpacing.md,
          PoraSpacing.lg,
          PoraSpacing.lg,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: PoraSpacing.lg),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(PoraSpacing.sm),
                      decoration: BoxDecoration(
                        color: context.colors.primaryTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        PhosphorIconsFill.lifebuoy,
                        color: context.colors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: PoraSpacing.md),
                    Expanded(
                      child: Text(l.supportMessage, style: PoraText.navTitle),
                    ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.sm),
                Text(
                  l.supportMessageBottomSheetTopDescription,
                  style: PoraText.small.copyWith(color: colors.textMuted),
                ),
                const SizedBox(height: PoraSpacing.lg),
                Wrap(
                  spacing: PoraSpacing.sm,
                  children: [
                    for (final kind in FeedbackKind.values)
                      ChoiceChip(
                        key: Key('feedback-kind-${kind.name}'),
                        label: Text(_label(kind)),
                        selected: _kind == kind,
                        showCheckmark: false,
                        elevation: 0,
                        pressElevation: 0,
                        shadowColor: Colors.transparent,
                        backgroundColor: colors.surfaceAlt,
                        selectedColor: colors.primaryTint,
                        side: BorderSide(
                          color: _kind == kind ? colors.primary : colors.border,
                        ),
                        labelStyle: PoraText.small.copyWith(
                          color: _kind == kind ? colors.primary : colors.ink,
                        ),
                        onSelected: _sending
                            ? null
                            : (_) => setState(() => _kind = kind),
                      ),
                  ],
                ),
                const SizedBox(height: PoraSpacing.md),
                Container(
                  decoration: BoxDecoration(
                    color: colors.surfaceAlt,
                    borderRadius: PoraRadii.input,
                    border: Border.all(color: colors.border),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: PoraSpacing.md,
                    vertical: PoraSpacing.xs,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: PoraSpacing.md),
                        child: Icon(
                          PhosphorIconsRegular.chatText,
                          color: colors.textSubtle,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: PoraSpacing.sm),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          enabled: !_sending,
                          minLines: 3,
                          maxLines: 8,
                          maxLength: 1000,
                          textInputAction: TextInputAction.newline,
                          style: PoraText.body,
                          decoration: InputDecoration(
                            hintText: _hint(_kind),
                            border: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            counterText: '',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PoraSpacing.md),
                PoraErrorSlot(
                  switch (_failure) {
                    null => null,
                    final failure => FailureText.of(
                      l,
                      failure,
                      title: l.supportFailed,
                    ),
                  },
                  onRetry: _send,
                  padding: const EdgeInsets.only(bottom: PoraSpacing.md),
                ),
                PoraPrimaryButton(
                  label: l.supportMessageBottomSheetSendButton,
                  icon: PhosphorIconsFill.paperPlaneTilt,
                  isLoading: _sending,
                  onPressed: _hasText && !_sending ? _send : null,
                ),
                const SizedBox(height: PoraSpacing.sm),
                PoraOutlineButton(
                  label: l.cancel,
                  onPressed: _sending
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: PoraSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      PhosphorIconsRegular.envelopeSimple,
                      size: 14,
                      color: colors.textSubtle,
                    ),
                    const SizedBox(width: PoraSpacing.xs),
                    Flexible(
                      child: Text(
                        l.supportMessageBottomSheetUnderButtonText,
                        style: PoraText.micro.copyWith(
                          color: colors.textSubtle,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
