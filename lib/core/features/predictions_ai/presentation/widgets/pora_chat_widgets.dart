import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/pora_card.dart';
import 'package:pora/core/internal/widgets/pora_motion.dart';

// Презентационные под-виджеты чата PORA (вынесены из pora_chat_sheet.dart).

class ChatSheetHeader extends StatelessWidget {
  const ChatSheetHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(PoraSpacing.lg, 12, 4, 4),
      child: Row(
        children: [
          Expanded(child: Text(l.advancedSettings, style: PoraText.title)),
          IconButton(
            icon: const Icon(PhosphorIconsRegular.x),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

/// Пустой чат: несколько готовых вопросов.
class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({
    super.key,
    required this.samples,
    required this.onSampleTap,
  });

  final List<String> samples;
  final ValueChanged<String> onSampleTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(PoraSpacing.lg),
      children: [
        const Center(child: PoraMotion(PoraClip.helper, size: 160)),
        const SizedBox(height: PoraSpacing.md),
        for (final s in samples)
          Padding(
            padding: const EdgeInsets.only(bottom: PoraSpacing.sm),
            child: PoraCard(
              padding: const EdgeInsets.all(PoraSpacing.lg),
              onTap: () => onSampleTap(s),
              child: Text(s, style: PoraText.body),
            ),
          ),
      ],
    );
  }
}

class ChatTypingIndicator extends StatefulWidget {
  const ChatTypingIndicator({super.key});
  @override
  State<ChatTypingIndicator> createState() => ChatTypingIndicatorState();
}

class ChatTypingIndicatorState extends State<ChatTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: PoraSpacing.screen, bottom: 4),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (_, _) {
              return Row(
                children: List.generate(3, (i) {
                  final p = ((_c.value + i * 0.2) % 1);
                  final s = 0.6 + 0.4 * (1 - (2 * p - 1).abs()).clamp(0, 1);
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Transform.scale(
                      scale: s,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
          const SizedBox(width: PoraSpacing.sm),
          Text(
            context.l10n.chatTyping,
            style: PoraText.small.copyWith(color: context.colors.textSubtle),
          ),
        ],
      ),
    );
  }
}

class ChatInputBar extends StatelessWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.busy,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: PoraSpacing.screen,
        right: PoraSpacing.screen,
        top: PoraSpacing.sm,
        bottom: MediaQuery.of(context).viewInsets.bottom + PoraSpacing.md,
      ),
      // Обычный TextField: цвета/бордер/hint берутся из InputDecorationTheme
      // (app_themes.dart). Send-кнопка вешается как suffixIcon.
      child: TextField(
        controller: controller,
        minLines: 1,
        maxLines: 4,
        maxLength: 2000,
        textInputAction: TextInputAction.send,
        onSubmitted: (_) => onSend(),
        style: PoraText.bodyLarge,
        decoration: InputDecoration(
          hintText: context.l10n.chatInputHint,
          counterText: '',
          suffixIcon: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChatSendBtn(busy: busy, onTap: onSend),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 46,
            minHeight: 40,
          ),
        ),
      ),
    );
  }
}

class ChatSendBtn extends StatelessWidget {
  const ChatSendBtn({super.key, required this.busy, required this.onTap});
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: busy
              ? context.colors.primary.withValues(alpha: 0.5)
              : context.colors.primary,
          shape: BoxShape.circle,
        ),
        child: busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(
                PhosphorIconsBold.paperPlaneTilt,
                color: Colors.white,
                size: 18,
              ),
      ),
    );
  }
}
