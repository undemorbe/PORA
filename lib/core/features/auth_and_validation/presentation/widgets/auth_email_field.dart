import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/string_extension.dart';
import 'package:pora/core/internal/formatters/email_input_formatter.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';

/// Почта, на которую придёт код; галочка — адрес похож на настоящий.
class AuthEmailField extends StatelessWidget {
  const AuthEmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final isValid = value.text.isValidEmail();
        final accent = isValid ? PoraColors.success : context.colors.textMuted;
        return TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          autofillHints: const [AutofillHints.email],
          style: PoraText.bodyLarge.copyWith(fontSize: 18),
          inputFormatters: const [EmailInputFormatter()],
          decoration: InputDecoration(
            hintText: 'you@example.com',
            prefixIcon: PhosphorIcon(
              PhosphorIconsRegular.envelopeSimple,
              size: 22,
              color: accent,
            ),
            suffixIcon: isValid
                ? PhosphorIcon(PhosphorIconsRegular.checkCircle, color: accent)
                : const SizedBox(width: 24),
          ),
        );
      },
    );
  }
}
