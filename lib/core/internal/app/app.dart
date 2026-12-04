import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:auto_route/auto_route.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/internal/analytics/analytics_observer.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/internal/di/injection_container.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/localization/l10n/locales.dart';
import 'package:pora/core/internal/localization/store/localization_store.dart';
import 'package:pora/core/internal/logging/logger.dart';
import 'package:pora/core/internal/router/app_router.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';
import 'package:pora/core/internal/theme/themes_colors/app_themes.dart';
import 'package:pora/core/internal/theme/store/theme_store.dart';
import 'package:pora/core/internal/widgets/app_messenger.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.injectionContainer});
  final InjectionContainer injectionContainer;

  @override
  Widget build(BuildContext context) {
    final router = injectionContainer.getIt<AppRouter>();
    final themeStore = injectionContainer.getIt<ThemeStore>();
    final localeStore = injectionContainer.getIt<LocalizationStore>();
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final useDynamic = Platform.isAndroid && lightDynamic != null;
        final lightTheme = useDynamic
            ? PoraTheme.light.copyWith(colorScheme: lightDynamic.harmonized())
            : PoraTheme.light;
        final darkTheme = (useDynamic && darkDynamic != null)
            ? PoraTheme.dark.copyWith(colorScheme: darkDynamic.harmonized())
            : PoraTheme.dark;
        return Observer(
          builder: (context) => MaterialApp.router(
            title: 'PORA',
            debugShowCheckedModeBanner: false,
            // Тема для пакетов, ещё не перешедших на material_ui
            // (talker_flutter, flutter_markdown_plus, liquid_glass_easy).
            builder: (context, child) =>
                // ignore: deprecated_member_use
                MaterialUiCompatibilityBridge(child: child!),
            scaffoldMessengerKey: appMessengerKey,
            //!Routing
            routerConfig: router.config(
              navigatorObservers: () => [
                TalkerRouteObserver(Logger.talker),
                PoraAnalyticsObserver(),
              ],
              reevaluateListenable: ReevaluateListenable.stream(
                injectionContainer.getIt<AuthState>().stream,
              ),
              deepLinkBuilder: (deepLink) {
                Logger.talker.debug(deepLink.path);
                if (deepLink.path.contains('/api/families/join')) {
                  final segments = deepLink.uri.pathSegments;
                  final code = segments.isNotEmpty ? segments.last : '';
                  return DeepLink([
                    const FamiliesRoute(),
                    InvitationConnectRoute(linkCode: code),
                  ]);
                } else {
                  // На ходу `defaultPath` заново открыл бы splash; тапы по
                  // виджету разбирает HomeWidgetLinks.
                  return deepLink.initial
                      ? DeepLink.defaultPath
                      : DeepLink.none;
                }
              },
            ),
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeStore.themeMode,
            themeAnimationDuration: const Duration(milliseconds: 320),
            themeAnimationCurve: Curves.easeOutCubic,

            //! Localization.
            supportedLocales: Locales.supportedLocales,
            locale: Locale(localeStore.currentLocale),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
          ),
        );
      },
    );
  }
}
