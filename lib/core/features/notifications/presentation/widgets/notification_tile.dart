import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Строка уведомления: заголовок, текст (с поддержкой Markdown), опциональный
/// переход по deeplink и время; точка — непрочитанное.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.title,
    required this.body,
    required this.time,
    this.unread = false,
    this.deeplink,
    this.actionLabel,
  });

  final String title;
  final String body;
  final String time;
  final bool unread;
  final String? deeplink;
  final String? actionLabel;

  bool get _hasMarkdown =>
      body.contains('**') ||
      body.contains('*') ||
      body.contains('](') ||
      body.contains('`') ||
      body.contains('\n- ') ||
      body.startsWith('#') ||
      body.startsWith('- ');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasLink = deeplink != null && deeplink!.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.all(PoraSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unread)
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 7, right: PoraSpacing.sm),
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty) Text(title, style: PoraText.bodyLarge),
                if (body.isNotEmpty) ...[
                  if (title.isNotEmpty) const SizedBox(height: 4),
                  if (_hasMarkdown)
                    MarkdownBody(
                      data: body,
                      shrinkWrap: true,
                      onTapLink: (_, href, _) {
                        if (href != null && href.isNotEmpty) {
                          DeepLinkHandler.instance.handleDeeplink(href);
                        }
                      },
                      styleSheet: MarkdownStyleSheet(
                        p: PoraText.body.copyWith(color: c.textMuted),
                        strong: PoraText.body.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w700,
                        ),
                        em: PoraText.body.copyWith(
                          color: c.textMuted,
                          fontStyle: FontStyle.italic,
                        ),
                        h1: PoraText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        h2: PoraText.bodyLarge.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        h3: PoraText.body.copyWith(
                          color: c.ink,
                          fontWeight: FontWeight.w700,
                        ),
                        listBullet: PoraText.body.copyWith(color: c.textMuted),
                        a: PoraText.body.copyWith(
                          color: c.primary,
                          decoration: TextDecoration.underline,
                        ),
                        code: PoraText.small.copyWith(
                          color: c.ink,
                          backgroundColor: c.surfaceAlt,
                        ),
                      ),
                    )
                  else
                    Text(
                      body,
                      style: PoraText.body.copyWith(color: c.textMuted),
                    ),
                ],
                if (hasLink) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        (actionLabel != null && actionLabel!.trim().isNotEmpty)
                            ? actionLabel!.trim()
                            : 'Открыть',
                        style: PoraText.small.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        PhosphorIconsBold.arrowRight,
                        size: 14,
                        color: c.primary,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: PoraSpacing.md),
          Text(time, style: PoraText.small.copyWith(color: c.textMuted)),
        ],
      ),
    );
  }
}
