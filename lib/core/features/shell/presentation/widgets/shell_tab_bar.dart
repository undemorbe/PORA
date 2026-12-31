import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/features/shell/presentation/widgets/glass_tab_bar.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';

/// Панель трёх главных вкладок: системная на iOS 26+, своя на остальных.
class ShellTabBar extends StatelessWidget {
  const ShellTabBar({
    super.key,
    required this.glass,
    required this.selected,
    required this.onSelected,
  });

  final bool glass;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (glass) {
      return GlassTabBar(
        selected: selected,
        onSelected: onSelected,
        tabs: [
          GlassTab(label: l.navList, symbol: 'square.grid.2x2'),
          GlassTab(label: l.navPora, symbol: 'clock'),
          GlassTab(label: l.navProfile, symbol: 'person'),
        ],
      );
    }
    return NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: onSelected,
      destinations: [
        NavigationDestination(
          icon: const Icon(PhosphorIconsRegular.squaresFour),
          selectedIcon: const Icon(PhosphorIconsFill.squaresFour),
          label: l.navList,
        ),
        NavigationDestination(
          icon: const Icon(PhosphorIconsRegular.clock),
          selectedIcon: const Icon(PhosphorIconsFill.clock),
          label: l.navPora,
        ),
        NavigationDestination(
          icon: const Icon(PhosphorIconsRegular.user),
          selectedIcon: const Icon(PhosphorIconsFill.user),
          label: l.navProfile,
        ),
      ],
    );
  }
}
