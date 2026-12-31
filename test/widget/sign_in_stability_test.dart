import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/social_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/password_auth_screen.dart';
import 'package:pora/core/features/auth_and_validation/presentation/widgets/resend_otp.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/extensions/either.dart';
import 'package:pora/core/internal/router/guard/auth_state.dart';

import '../helpers/fake_quick_sign_in.dart';
import '../helpers/fake_social_auth.dart';
import '../helpers/fake_tokens.dart';
import '../helpers/pora_harness.dart';

const _phone = Size(390, 844);

/// Сервер, который отвечает о способах входа по команде теста.
class _SlowSocialAuth extends FakeSocialAuth {
  // late: создаётся внутри теста, иначе ответ придёт мимо его часов.
  late final answer = Completer<List<SocialProvider>>();

  @override
  Future<Either<Failure, List<SocialProvider>>> providers() async =>
      Right(await answer.future);
}

class _SlowDevice extends FakeDeviceAuth {
  // late: создаётся внутри теста, иначе ответ придёт мимо его часов.
  late final answer = Completer<DeviceAuthMethod?>();

  @override
  Future<DeviceAuthMethod?> method() => answer.future;
}

void main() {
  late _SlowSocialAuth social;
  late _SlowDevice device;
  late FakeQuickSignInRepository sessions;

  setUpAll(loadPoraFonts);

  setUp(() {
    social = _SlowSocialAuth()..register();
    device = _SlowDevice();
    sessions = FakeQuickSignInRepository();
    GetIt.I
      ..registerSingleton<AuthState>(AuthState())
      ..registerFactory(
        () => QuickSignIn(
          sessions: sessions,
          device: device,
          tokens: FakeTokens(),
        ),
      );
  });

  tearDown(() => GetIt.I.reset());

  double top(WidgetTester t, String text) => t.getTopLeft(find.text(text)).dy;

  double opacity(WidgetTester t) => t
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(Form),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('late social providers move nothing on the sign-in screen', (
    t,
  ) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    const labels = ['Войти', 'Нет аккаунта? Создать', 'Войти по почте'];
    final before = [for (final label in labels) top(t, label)];

    social.answer.complete(SocialProvider.values);
    await t.pumpAndSettle();

    expect(find.byType(IconButton), findsWidgets);
    expect([for (final label in labels) top(t, label)], before);
  });

  testWidgets('without providers the reserved place closes smoothly', (
    t,
  ) async {
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    final before = top(t, 'Войти по почте');

    social.answer.complete(const []);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    final middle = top(t, 'Войти по почте');
    await t.pumpAndSettle();
    final after = top(t, 'Войти по почте');

    expect(middle, lessThan(before));
    expect(middle, greaterThan(after));
  });

  testWidgets('the form shows up together with the quick sign-in button', (
    t,
  ) async {
    sessions
      ..enabled = true
      ..session = 's';
    await pumpScreen(t, const PasswordAuthPage(), size: _phone);
    // Ответа ещё нет, но дольше 400 мс экран не ждёт.
    await t.pump(const Duration(milliseconds: 300));
    expect(opacity(t), 1);

    device.answer.complete(DeviceAuthMethod.faceId);
    await t.pumpAndSettle();
    expect(opacity(t), 1);
    expect(find.bySubtype<OutlinedButton>(), findsOne);
  });

  testWidgets('the resend timer turns into a link in the same place', (
    t,
  ) async {
    await pumpScreen(
      t,
      Scaffold(
        body: Column(
          children: [
            ResendOtp(onTap: () {}),
            const Text('below'),
          ],
        ),
      ),
    );
    final before = top(t, 'below');
    for (var i = 0; i < 32; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Отправить еще раз'), findsOne);
    expect(top(t, 'below'), before);
  });
}
