import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';

/// Строка настройки/детали: иконка · подпись · трейлинг (шеврон/пилюля/тумблер).
class PoraSettingRow extends StatelessWidget {
  const PoraSettingRow({
    super.key,
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.danger = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? context.colors.danger : context.colors.ink;
    final subtle = context.colors.textSubtle;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PoraSpacing.lg,
          vertical: PoraSpacing.xs,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              PhosphorIcon(icon, size: 22, color: color),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: PoraText.itemTitle.copyWith(color: color),
                    ),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: PoraSpacing.xxs),
                        child: Text(
                          subtitle!,
                          style: PoraText.small.copyWith(color: subtle),
                        ),
                      ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// «›» для строк, открывающих экран.
class PoraChevron extends StatelessWidget {
  const PoraChevron({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    PhosphorIconsRegular.caretRight,
    size: 18,
    color: context.colors.textSubtle,
  );
}
