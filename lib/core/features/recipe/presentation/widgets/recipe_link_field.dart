import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';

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
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.go,
            autocorrect: false,
            maxLength: 2048,
            onSubmitted: (_) => onParse(),
            decoration: const InputDecoration(
              hintText: 'https://…',
              counterText: '',
            ),
          ),
        ),
        const SizedBox(width: PoraSpacing.sm),
        FilledButton(
          onPressed: busy ? null : onParse,
          child: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.recipeParseButton),
        ),
      ],
    );
  }
}
