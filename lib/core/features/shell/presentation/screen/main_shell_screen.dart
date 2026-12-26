import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';
import 'package:pora/core/features/shell/presentation/widgets/exit_confirm_scope.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:pora/core/internal/extensions/l10n_extension.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';

/// Каркас приложения: три вкладки, каждая сохраняет своё состояние.
@RoutePage()
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  @override
  void initState() {
    super.initState();
    // Переход из пуша / виджета / ярлыка, пришедший до главного экрана.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => DeepLinkHandler.instance.flushPending(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ExitConfirmScope(
      prefs: GetIt.I<ExitConfirmPrefs>(),
      onExit: SystemNavigator.pop,
      child: AutoTabsScaffold(
        routes: const [GroupsRoute(), PredictionsRoute(), SettingsRoute()],
        animationDuration: Duration.zero,
        bottomNavigationBuilder: (_, tabs) => NavigationBar(
          selectedIndex: tabs.activeIndex,
          onDestinationSelected: tabs.setActiveIndex,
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
        ),
      ),
    );
  }
}
