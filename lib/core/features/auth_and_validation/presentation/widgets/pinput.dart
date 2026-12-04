import 'package:material_ui/material_ui.dart';
import 'package:pinput/pinput.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/extensions/string_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/themes_colors/light_colors/app_colors.dart';

/// 6-значный OTP-ввод в фирменном стиле Pora.
class PinputRoundedWithCustomCursor extends StatefulWidget {
  const PinputRoundedWithCustomCursor({
    super.key,
    required this.controller,
    this.onCompleted,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;

  @override
  State<PinputRoundedWithCustomCursor> createState() =>
      _PinputRoundedWithCustomCursorState();
}

class _PinputRoundedWithCustomCursorState
    extends State<PinputRoundedWithCustomCursor> {
  static const int _length = 6;

  final _focusNode = FocusNode();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final defaultPinTheme = PinTheme(
      width: 52,
      height: PoraSizes.fieldHeight,
      textStyle: PoraText.code.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: context.colors.primary,
      ),
      decoration: BoxDecoration(
        // surfaceAlt в dark ярче bg — на тёмном фоне ячейки видны.
        // В light он равен surface (белый) — тоже ок.
        color: c.surfaceAlt,
        borderRadius: PoraRadii.input,
        border: Border.all(color: c.border, width: 1.2),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      color: context.colors.primaryTint,
      borderRadius: PoraRadii.input,

      border: Border.all(color: context.colors.primary, width: 1.6),
    );

    final submittedPinTheme = defaultPinTheme.copyDecorationWith(
      color: context.colors.primaryTint,
      borderRadius: PoraRadii.input,
      border: Border.all(color: context.colors.primary),
    );

    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      color: PoraColors.surface,
      borderRadius: PoraRadii.input,
      border: Border.all(color: context.colors.danger, width: 1.4),
    );

    return Form(
      key: _formKey,
      child: Pinput(
        length: _length,
        autofocus: true,
        controller: widget.controller,
        focusNode: _focusNode,
        defaultPinTheme: defaultPinTheme,
        focusedPinTheme: focusedPinTheme,
        submittedPinTheme: submittedPinTheme,
        errorPinTheme: errorPinTheme,
        separatorBuilder: (_) => const SizedBox(width: PoraSpacing.sm),
        keyboardType: TextInputType.number,
        hapticFeedbackType: HapticFeedbackType.lightImpact,
        closeKeyboardWhenCompleted: true,
        pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
        errorTextStyle: PoraText.small.copyWith(color: context.colors.danger),
        validator: (value) {
          if (value == null || value.length < _length) {
            return context.l10n.otpValidationLength;
          }
          if (!value.isValidNumbers) {
            return context.l10n.otpValidationDigits;
          }
          return null;
        },
        cursor: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              width: 20,
              height: 2,
              decoration: BoxDecoration(
                color: context.colors.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        onCompleted: (pin) {
          if (_formKey.currentState?.validate() == true) {
            widget.onCompleted?.call(pin);
          }
        },
      ),
    );
  }
}
