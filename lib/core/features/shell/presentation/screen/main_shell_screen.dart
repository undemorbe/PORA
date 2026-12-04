import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/widgets/pora_bottom_nav.dart';

/// Каркас приложения: floating bottom nav + connectivity banner.
///
/// `AutoTabsScaffold` — вкладки сохраняют state, ленивый build.
/// `extendBody: true` — тело уходит за плавающую панель.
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
    return AutoTabsScaffold(
      extendBody: true,
      routes: [
        const GroupsRoute(),
        const PredictionsRoute(),
        const SettingsRoute(),
      ],
      transitionBuilder: (context, child, animation) =>
          FadeTransition(opacity: animation, child: child),
      bottomNavigationBuilder: (context, tabsRouter) {
        return RepaintBoundary(
          child: PoraBottomNav(
            current: PoraTab.values[tabsRouter.activeIndex],
            onTap: (tab) => tabsRouter.setActiveIndex(tab.index),
          ),
        );
      },
    );
  }
}
