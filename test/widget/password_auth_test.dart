import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/accept_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/controller/password_auth_store.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_auth_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_settings_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/quick_sign_in_button.dart';
import 'package:pora/core/features/settings/presentation/widgets/logout_dialog.dart';
import 'package:pora/core/features/settings/presentation/widgets/sign_in_settings_card.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

import '../helpers/fake_password_auth.dart';
import '../helpers/fake_quick_sign_in.dart';
import '../helpers/fake_social_auth.dart';
import '../helpers/fake_tokens.dart';
import '../helpers/pora_harness.dart';

const _phone = Size(390, 844);

void main() {
  late FakePasswordAuth server;
  late FakeQuickSignInRepository sessions;
  late FakeDeviceAuth device;
  late FakeTokens tokens;

  setUpAll(loadPoraFonts);

  setUp(() {
    server = FakePasswordAuth();
    sessions = FakeQuickSignInRepository();
    device = FakeDeviceAuth();
    tokens = FakeTokens();
    FakeSocialAuth().register();
    GetIt.I
      ..registerSingleton<AuthState>(AuthState())
      ..registerFactory(() => SignInWithPasswordUseCase(repository: server))
      ..registerFactory(() => RegisterWithPasswordUseCase(repository: server))
      ..registerFactory(() => GetPasswordLoginUseCase(repository: server))
      ..registerFactory(() => SetPasswordUseCase(repository: server))
      ..registerFactory(
        () => AcceptSignInUseCase(tokens: tokens, quickSignIn: sessions),
      )
      ..registerFactory(
        () => QuickSignIn(sessions: sessions, device: device, tokens: tokens),
      );
  });

  tearDown(() => GetIt.I.reset());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('sign-in checks fields before asking the server', (t) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.tap(find.text('Войти'));
    await settle(t);

    expect(find.text('Введите пароль'), findsOne);
    expect(find.textContaining('От 3 до 32 символов'), findsOne);
    expect(server.lastCall, isNull);
  });

  testWidgets('a wrong password is explained', (t) async {
    server.failure = const ApiFailure(
      code: ApiErrorCode.invalidCredentials,
      message: '',
      statusCode: 400,
    );
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.enterText(field('Логин'), 'Anya');
    await t.enterText(field('Пароль'), 'short');
    await t.tap(find.text('Войти'));
    await settle(t);

    expect(server.lastCall, 'signIn');
    expect(server.lastLogin, 'anya');
    expect(find.text('Неверный логин или пароль'), findsOne);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('the right password saves the session and opens the app', (
    t,
  ) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.enterText(field('Логин'), 'Anya');
    await t.enterText(field('Пароль'), 'x' * 8);
    await t.tap(find.text('Войти'));
    await t.pumpAndSettle();

    expect(server.lastCall, 'signIn');
    expect(server.lastLogin, 'anya');
    expect(tokens.saved?.refreshToken, 'new-refresh');
    expect(GetIt.I<AuthState>().status, AuthStatus.authenticated);
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('email code is the second way in, phone is not offered', (
    t,
  ) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    expect(find.textContaining('телефон'), findsNothing);
    await t.tap(find.text('Войти по почте'));
    await t.pumpAndSettle();
    expect(find.text('email-code-screen'), findsOne);
  });

  testWidgets('biometrics on the first screen open the app', (t) async {
    sessions
      ..enabled = true
      ..session = 's';
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.tap(find.text('Войти по отпечатку или лицу'));
    await t.pumpAndSettle();

    expect(device.prompts, 1);
    expect(tokens.refreshed, ['s']);
    expect(server.lastCall, isNull);
    expect(GetIt.I<AuthState>().status, AuthStatus.authenticated);
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('denied biometrics leave the user signed out', (t) async {
    sessions
      ..enabled = true
      ..session = 's';
    device.result = DeviceAuthResult.cancelled;
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.tap(find.text('Войти по отпечатку или лицу'));
    await settle(t);

    expect(tokens.refreshed, isEmpty);
    expect(GetIt.I<AuthState>().status, isNot(AuthStatus.authenticated));
    expect(field('Пароль'), findsOne);
  });

  testWidgets('registration applies password rules', (t) async {
    server.failure = const ConflictFailure(
      code: ApiErrorCode.loginTaken,
      message: '',
    );
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.tap(find.text('Нет аккаунта? Создать'));
    await settle(t);
    expect(find.textContaining('не восстановить'), findsOne);
    await t.enterText(field('Логин'), 'anya');
    await t.enterText(field('Пароль'), 'x' * 7);
    await t.tap(find.text('Зарегистрироваться'));
    await settle(t);
    expect(server.lastCall, isNull);

    await t.enterText(field('Пароль'), 'x' * 8);
    await t.tap(find.text('Зарегистрироваться'));
    await settle(t);
    expect(server.lastCall, 'register');
    expect(find.text('Этот логин уже занят'), findsOne);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('a new account is saved and asks for a profile', (t) async {
    server.status = 'notRegistered';
    final store = PasswordAuthStore()..toggleMode();
    expect(await store.submit(login: 'anya', password: 'x' * 8), isNull);
    expect(server.lastCall, 'register');
    expect(tokens.saved?.refreshToken, 'new-refresh');
    expect(store.needsProfile, isTrue);
    expect(store.isLoading, isFalse);
  });

  testWidgets('password is hidden until asked', (t) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    bool hidden() =>
        t.widget<EditableText>(find.byType(EditableText).last).obscureText;
    expect(hidden(), isTrue);
    await t.tap(find.byTooltip('Показать пароль'));
    await settle(t);
    expect(hidden(), isFalse);
  });

  testWidgets('current password is asked only when one is set', (t) async {
    await pumpScreen(t, const PasswordSettingsPage(), size: _phone);
    expect(field('Текущий пароль'), findsNothing);
    expect(field('Пароль'), findsOne);
  });

  testWidgets('changing a password sends the current one', (t) async {
    server.login = 'anya';
    await pumpScreen(t, const PasswordSettingsPage(), size: _phone);
    expect(find.text('anya'), findsOne);
    await t.enterText(field('Текущий пароль'), 'y' * 8);
    await t.enterText(field('Новый пароль'), 'x' * 8);
    await t.tap(find.text('Сохранить'));
    await settle(t);
    expect(server.lastCall, 'setPassword');
    expect(server.lastCurrentPassword, 'y' * 8);
    expect(find.text('Пароль сохранён'), findsOne);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('quick sign-in button needs a saved session', (t) async {
    await pumpScreen(t, const Scaffold(body: QuickSignInButton()));
    expect(find.byType(OutlinedButton), findsNothing);
  });

  testWidgets('an expired quick sign-in explains itself and hides', (t) async {
    sessions
      ..enabled = true
      ..session = 's';
    tokens.refreshFailure = const NotFoundFailure(
      code: ApiErrorCode.unknown,
      message: '',
    );
    await pumpScreen(t, const Scaffold(body: QuickSignInButton()));
    await t.tap(find.text('Войти по отпечатку или лицу'));
    await settle(t);
    expect(find.textContaining('Сохранённый вход устарел'), findsOne);
    expect(find.byType(OutlinedButton), findsNothing);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('switch turns on only after a confirmed owner', (t) async {
    device.result = DeviceAuthResult.cancelled;
    await pumpScreen(t, const Scaffold(body: SignInSettingsCard()));
    bool on() => t.widget<Switch>(find.byType(Switch)).value;
    await t.tap(find.byType(Switch));
    await settle(t);
    expect(on(), isFalse);

    device.result = DeviceAuthResult.success;
    await t.tap(find.byType(Switch));
    await settle(t);
    expect(on(), isTrue);
    expect(sessions.enabled, isTrue);

    await t.tap(find.byType(Switch));
    await settle(t);
    expect(on(), isFalse);
    expect(sessions.enabled, isFalse);
  });

  testWidgets('switch is hidden on a device without a lock', (t) async {
    device.available = null;
    await pumpScreen(t, const Scaffold(body: SignInSettingsCard()));
    expect(find.text('Логин и пароль'), findsOne);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('logout dialog fits a small screen with large text', (t) async {
    LogoutChoice? choice;
    await pumpScreen(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => choice = await askLogoutChoice(context),
          child: const Text('go'),
        ),
      ),
      textScale: 1.6,
    );
    await t.tap(find.text('go'));
    await settle(t);
    await shot(t, 'logout-dialog');
    await t.tap(find.text('Выйти и забыть аккаунт'));
    await settle(t);
    expect(choice, LogoutChoice.forgetAccount);
    expect(t.takeException(), isNull);
  });
}
