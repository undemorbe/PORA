import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/theme/text/app_text_styles.dart';

/// Шапка экрана: «назад», заголовок, действия справа.
class ScreenBackHeader extends StatelessWidget {
  const ScreenBackHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Стрелка стоит по краю текста, а не внутри 48 pt зоны нажатия.
        Transform.translate(
          offset: const Offset(-12, 0),
          child: IconButton(
            onPressed: () => context.router.maybePop(),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(PhosphorIconsRegular.caretLeft, size: 26),
          ),
        ),
        Expanded(child: Text(title, style: PoraText.title)),
        ?trailing,
      ],
    );
  }
}
