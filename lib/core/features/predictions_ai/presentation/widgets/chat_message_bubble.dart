import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/recipe/domain/chat_recipe_extractor.dart';
import 'package:pora/core/features/recipe/domain/entity/recipe.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.text,
    required this.fromUser,
    this.onImportRecipe,
    this.onReport,
  });

  final String text;
  final bool fromUser;

  /// Жалоба на ответ AI. `null` — кнопки нет (свои сообщения, уже отправлено).
  final VoidCallback? onReport;

  final void Function(RecipeEntity)? onImportRecipe;

  @override
  Widget build(BuildContext context) {
    final extraction = fromUser ? null : ChatRecipeExtractor.extract(text);
    final display = normalizeChatMarkdown(extraction?.cleanText ?? text);
    final recipe = extraction?.recipe;
    final c = context.colors;

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 8),
          child: child,
        ),
      ),
      child: Align(
        alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.82,
          ),
          child: Column(
            crossAxisAlignment: fromUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: PoraSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: fromUser ? context.colors.primary : c.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(fromUser ? 16 : 4),
                    bottomRight: Radius.circular(fromUser ? 4 : 16),
                  ),
                  border: fromUser
                      ? null
                      : Border.all(color: c.border, width: 1),
                ),
                child: MarkdownBody(
                  data: display,
                  selectable: true,
                  styleSheet: MarkdownStyleSheet(
                    a: TextStyle(
                      color: fromUser ? Colors.white : c.ink,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
              if (recipe != null && onImportRecipe != null)
                _RecipeCta(
                  recipe: recipe,
                  onTap: () => onImportRecipe!(recipe),
                ),
              if (!fromUser && onReport != null)
                TextButton.icon(
                  onPressed: onReport,
                  style: TextButton.styleFrom(
                    foregroundColor: c.textMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(PhosphorIconsRegular.flag, size: 14),
                  label: Text(
                    context.l10n.chatReportAi,
                    style: PoraText.small.copyWith(
                      color: context.colors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Converts GitHub-style markdown tables to compact bullet lists because the
/// chat markdown renderer does not lay out table columns reliably on mobile.
String normalizeChatMarkdown(String markdown) {
  final lines = markdown.split('\n');
  final output = <String>[];
  var index = 0;

  while (index < lines.length) {
    if (index + 1 < lines.length &&
        _isTableRow(lines[index]) &&
        _isTableDivider(lines[index + 1])) {
      final headers = _tableCells(lines[index]);
      index += 2;
      while (index < lines.length && _isTableRow(lines[index])) {
        final values = _tableCells(lines[index]);
        output.addAll(_tableRowAsList(headers, values));
        index++;
      }
      continue;
    }
    output.add(lines[index]);
    index++;
  }
  return output.join('\n');
}

bool _isTableRow(String line) =>
    line.contains('|') && _tableCells(line).length >= 2;

bool _isTableDivider(String line) {
  final cells = _tableCells(line);
  return cells.length >= 2 &&
      cells.every((cell) => RegExp(r'^:?-{3,}:?$').hasMatch(cell));
}

List<String> _tableCells(String line) {
  var value = line.trim();
  if (value.startsWith('|')) value = value.substring(1);
  if (value.endsWith('|')) value = value.substring(0, value.length - 1);
  return value.split('|').map((cell) => cell.trim()).toList();
}

List<String> _tableRowAsList(List<String> headers, List<String> values) {
  return [
    for (var i = 0; i < values.length; i++)
      '- **${i < headers.length ? headers[i] : 'Item'}:** ${values[i]}',
  ];
}

/// Плашка «Импортировать рецепт: TITLE · N ингредиентов» под пузырём.
class _RecipeCta extends StatelessWidget {
  const _RecipeCta({required this.recipe, required this.onTap});
  final RecipeEntity recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 6),
          child: child,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 4, left: 6, right: 6),
        child: PressScale(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: context.colors.primary.withValues(alpha: 0.4),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  PhosphorIconsFill.forkKnife,
                  size: 14,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${context.l10n.chatImportRecipeCta}: ${recipe.title} · ${recipe.ingredients.length}',
                    style: PoraText.small.copyWith(
                      color: context.colors.primaryDark,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  PhosphorIconsRegular.arrowRight,
                  size: 14,
                  color: context.colors.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
