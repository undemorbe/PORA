import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// «− 2 +». Недоступную сторону передавайте как null.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.label,
    this.onDecrement,
    this.onIncrement,
  });

  final String label;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    final style = IconButton.styleFrom(
      backgroundColor: context.colors.surfaceAlt,
      fixedSize: const Size.square(48),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: onDecrement,
          style: style,
          icon: const Icon(PhosphorIconsBold.minus, size: 18),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 72),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: PoraText.heading,
          ),
        ),
        IconButton(
          onPressed: onIncrement,
          style: style,
          icon: const Icon(PhosphorIconsBold.plus, size: 18),
        ),
      ],
    );
  }
}
