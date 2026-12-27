import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:auto_route/auto_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/social_auth_screen.dart';
import 'package:pora/core/features/item_detail/domain/usecase/add_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/get_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/mark_item_bought.dart';
import 'package:pora/core/features/item_detail/domain/usecase/notify_about_item.dart';
import 'package:pora/core/features/item_detail/domain/usecase/update_item.dart';
import 'package:pora/core/features/lists/domain/usecase/get_list_data.dart';
import 'package:pora/core/features/lists/domain/usecase/start_shopping_trip.dart';
import 'package:pora/core/internal/localization/l10n/generated/app_localizations.dart';
import 'package:pora/core/internal/cache/list_cache_patcher.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/theme/themes_colors/app_themes.dart';

import 'fake_repositories.dart';

void registerShop(FakeShop shop, {bool cache = false}) => GetIt.I
  ..registerFactory(() => GetConcreteListUseCase(listsRepository: shop))
  ..registerFactory(() => StartShoppingTripUseCase(listsRepository: shop))
  ..registerFactory(() => GetItemUseCase(repository: shop))
  ..registerFactory(() => AddItemUseCase(repository: shop))
  ..registerFactory(() => UpdateItemUseCase(repository: shop))
  ..registerFactory(() => MarkItemBoughtUseCase(repository: shop))
  ..registerFactory(() => NotifyAboutItemUseCase(repository: shop))
  ..registerSingleton<ListCachePatcher>(
    cache ? const ListCachePatcher() : _NoCache(),
  );

/// Настоящие шрифты и иконки: с тестовым Ahem ширина текста неправдоподобна.
Future<void> loadPoraFonts() async {
  final manifest = await rootBundle.loadStructuredData(
    'FontManifest.json',
    (raw) async => jsonDecode(raw) as List<dynamic>,
  );
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final font in (family['fonts'] as List).cast<Map>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Запись в Hive внутри testWidgets не завершается (фальшивое время).
class _NoCache implements ListCachePatcher {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class _Router extends RootStackRouter {
  _Router(this.screen);
  final Widget screen;

  @override
  List<AutoRoute> get routes => [
    NamedRouteDef(
      name: 'TestRoute',
      path: '/',
      initial: true,
      builder: (_, _) => screen,
    ),
    NamedRouteDef(
      name: PremiumRoute.name,
      path: '/premium',
      builder: (_, _) => const Scaffold(body: Text('premium-screen')),
    ),
    NamedRouteDef(
      name: RecipeImportRoute.name,
      path: '/recipe',
      builder: (_, _) => const Scaffold(body: Text('recipe-screen')),
    ),
    NamedRouteDef(
      name: InsightsRoute.name,
      path: '/insights',
      builder: (_, _) => const Scaffold(body: Text('insights-screen')),
    ),
    NamedRouteDef(
      name: AuthRoute.name,
      path: '/auth',
      builder: (_, _) => const Scaffold(body: Text('email-code-screen')),
    ),
    NamedRouteDef(
      name: SocialAuthRoute.name,
      path: '/social',
      builder: (_, data) =>
          SocialAuthPage(auth: data.argsAs<SocialAuthRouteArgs>().auth),
    ),
    NamedRouteDef(
      name: MainShellRoute.name,
      path: '/main',
      builder: (_, _) => const Scaffold(body: Text('main-screen')),
    ),
  ];
}

/// Экран телефона 320×640 (самый маленький) или другой [size].
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  Size size = const Size(320, 640),
  double textScale = 1,
  bool dark = false,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: PoraTheme.light,
        darkTheme: PoraTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('ru'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        routerConfig: _Router(screen).config(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 500));
}

/// PNG экрана, если задан каталог: `PORA_SHOTS=/tmp/shots flutter test …`.
Future<void> shot(WidgetTester tester, String name) async {
  final dir = Platform.environment['PORA_SHOTS'];
  if (dir == null) return;
  // SVG разбираются вне тестового времени.
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}
