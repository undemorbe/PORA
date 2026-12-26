import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pora/core/features/auth_and_validation/domain/entity/tokens_entity.dart';
import 'package:pora/core/features/auth_and_validation/domain/repository/auth_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/send_otp.dart';
import 'package:pora/core/features/auth_and_validation/presentation/screens/auth_screen.dart';
import 'package:pora/core/internal/errors/failure.dart';
import 'package:pora/core/internal/errors/success.dart';
import 'package:pora/core/internal/extensions/either.dart';

import '../helpers/pora_harness.dart';

/// Записывает адреса, на которые просили код, и отвечает ошибкой, чтобы экран
/// остался на месте.
class _Codes implements AuthRepository {
  final sent = <String>[];

  @override
  Future<Either<Failure, Success>> sendOtp({
    required String destination,
  }) async {
    sent.add(destination);
    return Left(const NetworkFailure('no code'));
  }

  @override
  Future<Either<Failure, TokensEntity>> verifyOtp({
    required String destination,
    required String otp,
    required String? deviceToken,
    required String deviceType,
  }) => throw UnimplementedError();
}

void main() {
  late _Codes codes;

  setUpAll(loadPoraFonts);

  setUp(() {
    codes = _Codes();
    GetIt.I.registerFactory(() => SendOtpUseCase(authRepository: codes));
  });

  tearDown(() => GetIt.I.reset());

  Future<void> submit(WidgetTester t, String text) async {
    await t.enterText(find.byType(TextField), text);
    await t.tap(find.text('Получить код'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a phone number is refused without asking the server', (t) async {
    await pumpScreen(t, const AuthPage(), size: const Size(390, 844));
    expect(find.textContaining('елефон'), findsNothing);
    for (final phone in ['+79001234567', '8 900 123-45-67']) {
      await submit(t, phone);
      expect(codes.sent, isEmpty, reason: phone);
    }
    expect(find.text('Неверный адрес почты'), findsOne);
    await t.pump(const Duration(seconds: 10));
  });

  testWidgets('an email gets a code', (t) async {
    await pumpScreen(t, const AuthPage(), size: const Size(390, 844));
    await submit(t, 'Anya@Example.com');
    expect(codes.sent, ['anya@example.com']);
    await t.pump(const Duration(seconds: 10));
  });
}
