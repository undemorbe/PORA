import 'package:get_it/get_it.dart';
import 'package:mobx/mobx.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/internal/errors/failure.dart';
part 'password_settings_store.g.dart';

class PasswordSettingsStore = _PasswordSettingsStoreBase
    with _$PasswordSettingsStore;

abstract class _PasswordSettingsStoreBase with Store {
  /// Текущий логин; пусто — пароль не задан, `null` — ещё не загружен.
  @observable
  String? login;

  @observable
  Failure? loadFailure;

  @observable
  bool isSaving = false;

  @computed
  bool get hasPassword => login?.isNotEmpty ?? false;

  @action
  Future<void> load() async {
    loadFailure = null;
    final result = await GetIt.I<GetPasswordLoginUseCase>().call();
    if (result.isRight) {
      login = result.right;
    } else {
      loadFailure = result.left;
    }
  }

  /// `null` — сохранено.
  @action
  Future<Failure?> save({
    required String login,
    required String password,
    required String currentPassword,
  }) async {
    isSaving = true;
    try {
      final result = await GetIt.I<SetPasswordUseCase>().call(
        login: login,
        password: password,
        currentPassword: hasPassword ? currentPassword : null,
      );
      return result.isLeft ? result.left : null;
    } finally {
      isSaving = false;
    }
  }
}
