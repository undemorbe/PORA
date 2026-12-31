import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/social_returns.dart';
import 'package:pora/core/features/invitation/domain/invite_code.dart';
import 'package:pora/core/internal/analytics/analytics_observer.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:pora/core/internal/di/injection_container.dart';
import 'package:pora/core/internal/feedback/tap_feedback.dart';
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
import 'package:pora/core/internal/widgets/soft_scroll.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Иконки системных панелей, видимые на фоне темы.
/// Цвета панелей не задаём: прозрачность обеспечивает `enableEdgeToEdge()`
/// в `MainActivity`, а `setStatusBarColor`/`setNavigationBarColor` устарели в Android 15.
SystemUiOverlayStyle statusBarStyle(Brightness theme) {
  final iconBrightness = theme == Brightness.dark
      ? Brightness.light
      : Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarIconBrightness: iconBrightness,
    statusBarBrightness: theme,
    systemNavigationBarIconBrightness: iconBrightness,
    systemNavigationBarContrastEnforced: false,
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.injectionContainer});
  final InjectionContainer injectionContainer;

  @override
  Widget build(BuildContext context) {
    final router = injectionContainer.getIt<AppRouter>();
    final themeStore = injectionContainer.getIt<ThemeStore>();
    final localeStore = injectionContainer.getIt<LocalizationStore>();
    return Observer(
      builder: (context) => MaterialApp.router(
        title: 'PORA',
        debugShowCheckedModeBanner: false,
        // Тема для пакетов, ещё не перешедших на material_ui
        // (talker_flutter, flutter_markdown_plus).
        builder: (context, child) =>
            // ignore: deprecated_member_use
            MaterialUiCompatibilityBridge(
              // Экран со своим стилем (режим «В магазине») перекрывает его.
              child: AnnotatedRegion(
                value: statusBarStyle(Theme.of(context).brightness),
                child: TapFeedback(child: child!),
              ),
            ),
        scaffoldMessengerKey: appMessengerKey,
        scrollBehavior: const SoftScrollBehavior(),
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
              final rawCode = segments.isNotEmpty ? segments.last : '';
              final code = parseInviteCode(rawCode);
              if (code != null) {
                return DeepLink([
                  const MainShellRoute(),
                  InvitationConnectRoute(linkCode: code),
                ]);
              }
              return deepLink.initial ? DeepLink.defaultPath : DeepLink.none;
            } else {
              // Возврат из браузера или бота подхватит экран входа.
              injectionContainer.getIt<SocialReturns>().accept(deepLink.uri);
              // На ходу `defaultPath` заново открыл бы splash; тапы по
              // виджету разбирает HomeWidgetLinks.
              return deepLink.initial ? DeepLink.defaultPath : DeepLink.none;
            }
          },
        ),
        theme: PoraTheme.light,
        darkTheme: PoraTheme.dark,
        themeMode: themeStore.themeMode,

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
  }
}
