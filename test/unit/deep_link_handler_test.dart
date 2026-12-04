import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/router/app_router.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

class _FakeRouter extends AppRouter {
  _FakeRouter(super.auth);

  bool shellOpen = false;
  final opened = <PageRouteInfo>[];

  @override
  List<RouteData> get stackData => shellOpen ? [_ShellData()] : [];

  @override
  Future<T?> push<T extends Object?>(
    PageRouteInfo route, {
    OnNavigationFailure? onFailure,
  }) async {
    opened.add(route);
    return null;
  }

  @override
  Future<dynamic> navigate(
    PageRouteInfo route, {
    OnNavigationFailure? onFailure,
  }) async {
    opened.add(route);
  }
}

class _ShellData extends Fake implements RouteData {
  @override
  String get name => MainShellRoute.name;
}

void main() {
  late _FakeRouter router;
  final handler = DeepLinkHandler.instance;

  setUp(() {
    final auth = AuthState()..setAuthenticated();
    router = _FakeRouter(auth);
    GetIt.I
      ..registerSingleton<AuthState>(auth)
      ..registerSingleton<AppRouter>(router);
  });

  tearDown(() => GetIt.I.reset());

  test(
    'link received during splash opens once the main screen is up',
    () async {
      await handler.handle({'screen': 'list', 'list-id': 'l-1'});
      expect(router.opened, isEmpty);

      router.shellOpen = true;
      await handler.flushPending();
      await handler.flushPending();

      expect(router.opened.single.routeName, ListRoute.name);
    },
  );

  test('tabs open inside the main shell', () async {
    router.shellOpen = true;
    await handler.handle({'screen': 'pora'});

    final route = router.opened.single;
    expect(route.routeName, MainShellRoute.name);
    expect(route.initialChildren?.single.routeName, PredictionsRoute.name);
  });
}
