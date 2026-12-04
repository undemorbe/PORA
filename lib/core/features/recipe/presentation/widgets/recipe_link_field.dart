import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';

/// Поле ссылки на рецепт + кнопка «Разобрать».
class RecipeLinkField extends StatelessWidget {
  const RecipeLinkField({
    super.key,
    required this.controller,
    required this.onParse,
    this.busy = false,
  });

  final TextEditingController controller;
  final VoidCallback onParse;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: PoraRadii.input,
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          PhosphorIcon(
            PhosphorIconsRegular.link,
            size: 16,
            color: context.colors.textSubtle,
          ),
          const SizedBox(width: PoraSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              autocorrect: false,
              onSubmitted: (_) => onParse(),
              style: PoraText.body.copyWith(color: PoraColors.textSecondary),
              decoration: const InputDecoration(
                hintText: 'https://…',
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
          GestureDetector(
            onTap: busy ? null : onParse,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: busy ? context.colors.textMuted : PoraColors.primary,
                borderRadius: PoraRadii.md,
              ),
              child: busy
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: PoraColors.inkInverse,
                      ),
                    )
                  : Text(
                      context.l10n.recipeParseButton,
                      style: PoraText.micro.copyWith(
                        fontSize: 13,
                        color: PoraColors.inkInverse,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
