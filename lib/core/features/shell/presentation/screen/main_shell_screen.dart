import 'dart:io' show Platform;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/shell/data/exit_confirm_prefs.dart';
import 'package:pora/core/features/shell/domain/liquid_glass.dart';
import 'package:pora/core/features/shell/presentation/widgets/exit_confirm_scope.dart';
import 'package:pora/core/features/shell/presentation/widgets/shell_tab_bar.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';

/// Каркас приложения: три вкладки, каждая сохраняет своё состояние.
@RoutePage()
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  static final _glass = supportsLiquidGlass(
    isIOS: Platform.isIOS,
    osVersion: Platform.operatingSystemVersion,
  );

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
    return ExitConfirmScope(
      prefs: GetIt.I<ExitConfirmPrefs>(),
      onExit: SystemNavigator.pop,
      child: AutoTabsScaffold(
        routes: const [GroupsRoute(), PredictionsRoute(), SettingsRoute()],
        animationDuration: Duration.zero,
        // Стекло просвечивает: содержимое вкладок проходит под панелью.
        extendBody: _glass,
        bottomNavigationBuilder: (_, tabs) => ShellTabBar(
          glass: _glass,
          selected: tabs.activeIndex,
          onSelected: tabs.setActiveIndex,
        ),
      ),
    );
  }
}
