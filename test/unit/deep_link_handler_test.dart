import 'package:auto_route/auto_route.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/features/lists/domain/list_entry.dart';
import 'package:pora/core/features/lists/domain/shopping_trip.dart';
import 'package:pora/core/internal/notifications/deep_link_handler.dart';
import 'package:pora/core/internal/notifications/shopping_trip_service.dart';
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

  test('a push about friends opens the friends screen', () async {
    router.shellOpen = true;
    await handler.handle({'type': 'friend-request', 'screen': 'friends'});
    expect(router.opened.single.routeName, FriendsRoute.name);
  });

  test('quick actions tell the list what to start with', () async {
    router.shellOpen = true;
    for (final entry in ['add', 'shop', 'unknown', null]) {
      await handler.handle({
        'screen': 'list',
        'list-id': 'l-1',
        'entry': ?entry,
      });
    }

    expect(
      [for (final r in router.opened) (r.args! as ListRouteArgs).entry],
      [ListEntry.add, ListEntry.shop, null, null],
    );
  });

  test('tap on the current shopping trip does not stack its list', () async {
    router.shellOpen = true;
    final trips = ShoppingTripService.instance;
    await trips.show(
      const ShoppingTrip(
        listId: 'l-1',
        listName: 'L',
        total: 1,
        left: 1,
        items: [TripItem(id: '1', name: 'Milk')],
        labels: TripLabels(take: 't', next: 'n', done: 'd', channel: 'c'),
      ),
    );
    addTearDown(trips.end);

    await handler.handle({'screen': 'list', 'list-id': 'l-1'});
    expect(router.opened, isEmpty);

    await handler.handle({'screen': 'list', 'list-id': 'l-2'});
    await handler.handle({'screen': 'list', 'list-id': 'l-1', 'entry': 'add'});
    expect(router.opened, hasLength(2));
  });

  test('tabs open inside the main shell', () async {
    router.shellOpen = true;
    await handler.handle({'screen': 'pora'});

    final route = router.opened.single;
    expect(route.routeName, MainShellRoute.name);
    expect(route.initialChildren?.single.routeName, PredictionsRoute.name);
  });

  test('broadcast deeplinks route to premium, week_menu, and list', () async {
    router.shellOpen = true;
    await handler.handleDeeplink('premium');
    await handler.handleDeeplink('pora://week_menu');
    await handler.handleDeeplink('list:abc-123');

    expect(router.opened.map((r) => r.routeName).toList(), [
      PremiumRoute.name,
      WeekMenuRoute.name,
      ListRoute.name,
    ]);
    expect((router.opened.last.args! as ListRouteArgs).listId, 'abc-123');
  });
}
