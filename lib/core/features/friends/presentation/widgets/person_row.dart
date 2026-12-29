import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/friends/domain/friend.dart';
import 'package:pora/core/internal/extensions/color_parser.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/widgets/pora_avatar.dart';

/// Имя для экрана: пустое ещё не вписали в профиль.
String friendName(BuildContext context, FriendUser user) =>
    user.fullName.isEmpty ? context.l10n.friendsNoName : user.fullName;

/// Строка о человеке: фото, имя, подпись. [actions] встают под текстом,
/// чтобы кнопки не сжимали имя на узком экране.
class PersonRow extends StatelessWidget {
  const PersonRow({
    super.key,
    required this.user,
    this.title,
    this.subtitle,
    this.trailing,
    this.actions = const [],
    this.onTap,
  });

  final FriendUser user;

  /// Вместо имени, например название списка в приглашении.
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final name = friendName(context, user);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PoraSpacing.lg,
          vertical: PoraSpacing.md,
        ),
        child: Row(
          children: [
            PoraAvatar(
              initial: name.characters.first,
              color: personColor(user.id),
              imageUrl: user.imageUrl,
              size: 44,
            ),
            const SizedBox(width: PoraSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title ?? name, style: PoraText.itemTitle),
                  if (subtitle case final subtitle?) ...[
                    const SizedBox(height: PoraSpacing.xxs),
                    Text(
                      subtitle,
                      style: PoraText.small.copyWith(
                        color: context.colors.textSubtle,
                      ),
                    ),
                  ],
                  if (actions.isNotEmpty) ...[
                    const SizedBox(height: PoraSpacing.sm),
                    Wrap(
                      spacing: PoraSpacing.sm,
                      runSpacing: PoraSpacing.sm,
                      children: actions,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing case final trailing?) ...[
              const SizedBox(width: PoraSpacing.sm),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}

/// Кнопка внутри строки.
class RowButton extends StatelessWidget {
  const RowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    const size = Size(0, 44);
    const padding = EdgeInsets.symmetric(horizontal: PoraSpacing.lg);
    final text = Text(
      label,
      style: PoraText.small.copyWith(fontWeight: FontWeight.w600),
    );
    return primary
        ? ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              minimumSize: size,
              padding: padding,
            ),
            child: text,
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              minimumSize: size,
              padding: padding,
              backgroundColor: context.colors.border,
            ),
            child: text,
          );
  }
}
