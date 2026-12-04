import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Строка уведомления: заголовок, текст, время; точка — непрочитанное.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    super.key,
    required this.title,
    required this.body,
    required this.time,
    this.unread = false,
  });

  final String title;
  final String body;
  final String time;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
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
                if (body.isNotEmpty)
                  Text(body, style: PoraText.body.copyWith(color: c.textMuted)),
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
