import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/theme/constant/additional_constants.dart';
import 'package:pora/core/internal/theme/context_colors.dart';

/// Пункт меню «…».
class PoraMenuAction {
  const PoraMenuAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Опасное действие: красное и отделено чертой.
  final bool danger;
}

/// Кнопка «…» с меню: у каждого пункта иконка и подпись.
class PoraMenuButton extends StatelessWidget {
  const PoraMenuButton({
    super.key,
    required this.actions,
    this.menuKey,
    this.tooltip,
    this.iconSize = 28,
  });

  /// Вызывается при открытии — пункты всегда по свежим данным.
  final List<PoraMenuAction> Function() actions;

  /// Чтобы открыть меню не только кнопкой, например долгим нажатием.
  final GlobalKey<PopupMenuButtonState<PoraMenuAction>>? menuKey;
  final String? tooltip;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PoraMenuAction>(
      key: menuKey,
      tooltip: tooltip ?? context.l10n.more,
      onSelected: (action) => action.onTap(),
      icon: Icon(PhosphorIconsBold.dotsThree, size: iconSize),
      itemBuilder: (context) {
        final all = actions();
        final danger = all.where((a) => a.danger);
        final safe = all.where((a) => !a.danger);
        return [
          for (final a in safe) _item(context, a),
          if (safe.isNotEmpty && danger.isNotEmpty)
            PopupMenuDivider(color: context.colors.divider),
          for (final a in danger) _item(context, a),
        ];
      },
    );
  }

  PopupMenuItem<PoraMenuAction> _item(BuildContext context, PoraMenuAction a) {
    final color = a.danger ? context.colors.danger : null;
    return PopupMenuItem(
      value: a,
      child: Row(
        children: [
          Icon(a.icon, size: 22, color: color),
          const SizedBox(width: PoraSpacing.md),
          Flexible(
            child: Text(a.label, style: TextStyle(color: color)),
          ),
        ],
      ),
    );
  }
}
