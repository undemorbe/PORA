import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';
import 'package:pora/core/internal/widgets/press_scale.dart';

/// Плоская карточка-поверхность. С [onTap] — нажимается целиком.
class PoraCard extends StatelessWidget {
  const PoraCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = PoraRadii.card,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final card = Material(
      color: color ?? context.colors.surface,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
    return PressBounce(enabled: onTap != null, child: card);
  }
}
