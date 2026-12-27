import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/accept_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/password_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_auth_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_settings_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/social_auth_screen.dart';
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
  late FakePasswordAuth passwords;
  late FakeSocialAuth social;
  late FakeTokens tokens;

  setUpAll(loadPoraFonts);

  setUp(() {
    passwords = FakePasswordAuth();
    social = FakeSocialAuth(available: SocialProvider.values);
    tokens = FakeTokens();
    social.register();
    final sessions = FakeQuickSignInRepository();
    GetIt.I
      ..registerSingleton<AuthState>(AuthState())
      ..registerFactory(() => GetPasswordLoginUseCase(repository: passwords))
      ..registerFactory(
        () => AcceptSignInUseCase(tokens: tokens, quickSignIn: sessions),
      )
      ..registerFactory(
        () => QuickSignIn(
          sessions: sessions,
          device: FakeDeviceAuth(),
          tokens: tokens,
        ),
      );
  });

  tearDown(() => GetIt.I.reset());

  /// Курсор поля кода мигает всегда: `pumpAndSettle` с ним не завершается.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  void comeBack(String query) =>
      social.returns.accept(Uri.parse('pora://auth?$query'));

  testWidgets('no icons when the server offers nothing', (t) async {
    social.available = const [];
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    expect(find.byTooltip('Вход через Telegram'), findsNothing);
    expect(find.text('Забыли пароль?'), findsNothing);
  });

  testWidgets('Google: icon, browser, return, app', (t) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    expect(find.byTooltip('Вход через Telegram'), findsOne);
    expect(find.byTooltip('Вход через Apple'), findsOne);
    await t.ensureVisible(find.byTooltip('Вход через Google'));
    await t.tap(find.byTooltip('Вход через Google'));
    await t.pumpAndSettle();
    expect(social.opened.single.provider, SocialProvider.google);
    expect(find.byType(SocialAuthPage), findsOne);

    comeBack('code=one-time');
    await t.pumpAndSettle();
    expect(social.calls.last, {'complete': 's', 'code': 'one-time'});
    expect(tokens.saved?.refreshToken, 'new-refresh');
    expect(GetIt.I<AuthState>().status, AuthStatus.authenticated);
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('a cancelled Google sign-in returns to the form', (t) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.ensureVisible(find.byTooltip('Вход через Google'));
    await t.tap(find.byTooltip('Вход через Google'));
    await t.pumpAndSettle();
    comeBack('error=cancelled');
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Вход отменён'), findsOne);
    expect(find.byType(SocialAuthPage), findsNothing);
    expect(tokens.saved, isNull);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('Telegram: the code from the bot can be typed', (t) async {
    await pumpScreen(
      t,
      SocialAuthPage(auth: pendingSocial(SocialProvider.telegram)),
      size: _phone,
    );
    await t.enterText(find.byType(EditableText), '123456');
    await t.pumpAndSettle();
    expect(social.calls, [
      {'complete': 'stored-secret', 'code': '123456'},
    ]);
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('Telegram: the link from the bot sends the code once', (t) async {
    await pumpScreen(
      t,
      SocialAuthPage(auth: pendingSocial(SocialProvider.telegram)),
      size: _phone,
    );
    comeBack('code=123456');
    await t.pumpAndSettle();
    expect(social.calls.length, 1);
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('a wrong code is explained and can be retyped', (t) async {
    social.failure = const ApiFailure(
      code: ApiErrorCode.socialCodeInvalid,
      message: '',
      statusCode: 400,
    );
    await pumpScreen(
      t,
      SocialAuthPage(auth: pendingSocial(SocialProvider.telegram)),
      size: _phone,
    );
    await t.enterText(find.byType(EditableText), '123456');
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Код неверный или устарел'), findsOne);
    expect(tokens.saved, isNull);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('recovery waits for a new password', (t) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await t.ensureVisible(find.text('Забыли пароль?'));
    await t.tap(find.text('Забыли пароль?'));
    await settle(t);
    expect(social.opened.single.purpose, SocialPurpose.recover);

    comeBack('code=123456');
    await settle(t);
    expect(social.calls.length, 1, reason: 'only the start so far');

    final password = find.widgetWithText(TextFormField, 'Новый пароль');
    await t.enterText(password, 'x' * 7);
    await t.tap(find.text('Сохранить и войти'));
    await settle(t);
    expect(social.calls.length, 1);

    await t.enterText(password, 'x' * 8);
    await t.tap(find.text('Сохранить и войти'));
    await settle(t);
    expect(social.calls.last, {
      'recover': 's',
      'code': '123456',
      'password': 'x' * 8,
    });
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('a sign-in finished after a restart is picked up', (t) async {
    social.stored = pendingSocial(SocialProvider.apple);
    comeBack('code=abc');
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    await settle(t);
    expect(social.calls.single, {'complete': 'stored-secret', 'code': 'abc'});
    expect(find.text('main-screen'), findsOne);
  });

  testWidgets('linking Telegram asks for the current password', (t) async {
    passwords.login = 'anya';
    await pumpScreen(t, const PasswordSettingsPage(), size: _phone);
    await settle(t);
    expect(find.text('Привязан'), findsNothing);
    final row = find.text('Восстановление через Telegram');
    await t.ensureVisible(row);
    await t.tap(row);
    await settle(t);
    await t.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(EditableText),
      ),
      'y' * 8,
    );
    await t.tap(find.text('Продолжить'));
    await settle(t);
    expect(social.calls.single, {
      'link': SocialProvider.telegram,
      'current': 'y' * 8,
    });

    comeBack('code=123456');
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    expect(social.calls.last, {'complete-link': 's', 'code': '123456'});
    expect(find.text('Telegram привязан'), findsOne);
    expect(find.text('Привязан'), findsOne);
    expect(find.textContaining('привязать другой'), findsOne);
    expect(tokens.saved, isNull, reason: 'the session stays the same');
    await t.pump(const Duration(seconds: 10));
  });
}
