import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/accept_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/social_auth.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/notifications/notification_service.dart';
part 'social_auth_store.g.dart';

class SocialAuthStore = _SocialAuthStoreBase with _$SocialAuthStore;

abstract class _SocialAuthStoreBase with Store {
  @observable
  bool isLoading = false;

  /// Сервер ещё не знает имени: после входа нужен экран профиля.
  bool needsProfile = false;

  /// `null` — успех; после входа и восстановления сессия уже сохранена.
  @action
  Future<Failure?> finish(
    PendingSocialAuth auth, {
    required String code,
    String password = '',
  }) async {
    isLoading = true;
    try {
      final notifications = NotificationService.instance;
      final result = await GetIt.I<SocialAuth>().finish(
        auth,
        code: code,
        password: password,
        deviceToken: notifications.fcmToken,
        deviceType: notifications.deviceType,
      );
      if (result.isLeft) return result.left;
      final session = result.right;
      if (session == null) return null;
      needsProfile = !session.isRegistered;
      final saved = await GetIt.I<AcceptSignInUseCase>().call(session);
      return saved.isLeft ? saved.left : null;
    } finally {
      isLoading = false;
    }
  }
}
