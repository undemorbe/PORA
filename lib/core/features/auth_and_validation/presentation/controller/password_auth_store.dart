import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/accept_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
part 'password_auth_store.g.dart';

class PasswordAuthStore = _PasswordAuthStoreBase with _$PasswordAuthStore;

abstract class _PasswordAuthStoreBase with Store {
  @observable
  bool isRegistering = false;

  @observable
  bool isLoading = false;

  /// Сервер ещё не знает имени: после входа нужен экран профиля.
  bool needsProfile = false;

  @action
  void toggleMode() => isRegistering = !isRegistering;

  /// Входит или регистрирует; `null` — успех, сессия сохранена.
  @action
  Future<Failure?> submit({
    required String login,
    required String password,
  }) async {
    isLoading = true;
    try {
      final notifications = NotificationService.instance;
      final result = isRegistering
          ? await GetIt.I<RegisterWithPasswordUseCase>().call(
              login: login,
              password: password,
              deviceToken: notifications.fcmToken,
              deviceType: notifications.deviceType,
            )
          : await GetIt.I<SignInWithPasswordUseCase>().call(
              login: login,
              password: password,
              deviceToken: notifications.fcmToken,
              deviceType: notifications.deviceType,
            );
      if (result.isLeft) return result.left;
      needsProfile = !result.right.isRegistered;
      final saved = await GetIt.I<AcceptSignInUseCase>().call(result.right);
      return saved.isLeft ? saved.left : null;
    } finally {
      isLoading = false;
    }
  }
}
