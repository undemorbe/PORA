import 'package:auto_route/auto_route.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_guard.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

@AutoRouterConfig(replaceInRouteName: 'Screen|Page,Route')
class AppRouter extends RootStackRouter {
  AppRouter(this._auth);

  final AuthState _auth;
  late final AuthGuard _authGuard = AuthGuard(_auth);

  @override
  List<AutoRoute> get routes => [
    _faded(page: SplashRoute.page, path: "/${SplashRoute.name}", initial: true),
    AutoRoute(page: AuthRoute.page, path: "/${AuthRoute.name}"),
    AutoRoute(
      page: OTPConfirmationRoute.page,
      path: "/${OTPConfirmationRoute.name}",
    ),
    _faded(page: PasswordAuthRoute.page, path: "/${PasswordAuthRoute.name}"),
    AutoRoute(page: SocialAuthRoute.page, path: "/${SocialAuthRoute.name}"),
    _faded(
      page: MainShellRoute.page,
      path: "/main",
      guards: [_authGuard],
      children: [
        AutoRoute(page: GroupsRoute.page, path: "groups", initial: true),
        AutoRoute(page: PredictionsRoute.page, path: "pora"),
        AutoRoute(page: SettingsRoute.page, path: "profile"),
      ],
    ),
    AutoRoute(
      page: ItemDetailRoute.page,
      path: "/${ItemDetailRoute.name}",
      guards: [_authGuard],
    ),

    AutoRoute(
      page: ListRoute.page,
      path: "/${ListRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: ShopModeRoute.page,
      path: "/${ShopModeRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: InviteRoute.page,
      path: "/${InviteRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: FriendsRoute.page,
      path: "/${FriendsRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: FriendActivityRoute.page,
      path: "/${FriendActivityRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: InvitationConnectRoute.page,
      path: "/api/families/join/:link_code",
    ),

    AutoRoute(
      page: RecipeImportRoute.page,
      path: "/${RecipeImportRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: WeekMenuRoute.page,
      path: "/${WeekMenuRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: InsightsRoute.page,
      path: "/${InsightsRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: NotificationsRoute.page,
      path: "/${NotificationsRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: AdvancedSettingsRoute.page,
      path: "/${AdvancedSettingsRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: PasswordSettingsRoute.page,
      path: "/${PasswordSettingsRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: HelpRoute.page,
      path: "/${HelpRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: AiConfigRoute.page,
      path: "/${AiConfigRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: PremiumRoute.page,
      path: "/${PremiumRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: MembersRoute.page,
      path: "/${MembersRoute.name}",
      guards: [_authGuard],
    ),
    AutoRoute(
      page: UserCreateProfileRoute.page,
      path: "/${UserCreateProfileRoute.name}",
    ),
  ];

  /// Корневые экраны сменяют друг друга, а не ложатся стопкой: вместо сдвига
  /// вбок — проявление.
  static CustomRoute<void> _faded({
    required PageInfo page,
    required String path,
    bool initial = false,
    List<AutoRouteGuard> guards = const [],
    List<AutoRoute>? children,
  }) => CustomRoute<void>(
    page: page,
    path: path,
    initial: initial,
    guards: guards,
    children: children,
    transitionsBuilder: TransitionsBuilders.fadeIn,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 220),
  );
}
