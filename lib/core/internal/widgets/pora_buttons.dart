import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

/// Главное действие экрана. Вид — из `elevatedButtonTheme`.
class PoraPrimaryButton extends StatelessWidget {
  const PoraPrimaryButton({
    super.key,
    this.isLoading,
    required this.label,
    this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool? isLoading;

  @override
  Widget build(BuildContext context) {
    final busy = isLoading == true;
    final child = busy
        ? SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: context.colors.onPrimary,
            ),
          )
        : Text(label, textAlign: TextAlign.center);
    // Пустой обработчик вместо null: кнопка не сереет на время запроса.
    final onTap = busy ? () {} : onPressed;
    final button = icon == null || busy
        ? ElevatedButton(onPressed: onTap, child: child)
        : ElevatedButton.icon(
            onPressed: onTap,
            icon: PhosphorIcon(icon!, size: 20),
            label: child,
          );
    return PressBounce(enabled: onPressed != null && !busy, child: button);
  }
}

/// Второстепенное действие. Вид — из `outlinedButtonTheme`.
class PoraOutlineButton extends StatelessWidget {
  const PoraOutlineButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => PressBounce(
    enabled: onPressed != null,
    child: OutlinedButton(
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
