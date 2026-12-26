import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

/// Первый экран после запуска: списки или вход. Других развилок нет.
PageRouteInfo startRoute([AuthState? auth]) {
  final status = (auth ?? GetIt.I<AuthState>()).status;
  return status == AuthStatus.authenticated
      ? const MainShellRoute()
      : const PasswordAuthRoute();
}
