import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:get_it/get_it.dart';
import 'package:pora/core/internal/notifications/device_token_sync.dart';
import 'package:pora/core/internal/router/app_router.gr.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

/// Переход внутрь приложения после входа любым способом. Авторизацию
/// выставляем только здесь, перед самой заменой маршрутов.
Future<void> openAppAfterSignIn(
  StackRouter router, {
  required bool needsProfile,
}) async {
  if (needsProfile) {
    await router.replaceAll([UserCreateProfileRoute()]);
    return;
  }
  GetIt.I<AuthState>().setAuthenticated();
  unawaited(syncDeviceToken());
  await router.replaceAll([const MainShellRoute()]);
}
