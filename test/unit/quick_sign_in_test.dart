import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:pora/core/features/auth_and_validation/data/datasource/local/quick_sign_in_store.dart';
import 'package:pora/core/features/auth_and_validation/data/models/jwt_models/tokens_model.dart';
import 'package:pora/core/features/auth_and_validation/data/service/local_device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/accept_sign_in.dart';
import 'package:pora/core/features/auth_and_validation/domain/usecase/quick_sign_in.dart';
import 'package:pora/core/internal/errors/api_error_code.dart';
import 'package:pora/core/internal/errors/failure.dart';

import '../helpers/fake_quick_sign_in.dart';
import '../helpers/fake_tokens.dart';

void main() {
  late FakeQuickSignInRepository sessions;
  late FakeDeviceAuth device;
  late FakeTokens tokens;
  late QuickSignIn quick;

  setUp(() {
    sessions = FakeQuickSignInRepository(enabled: true, session: 'saved');
    device = FakeDeviceAuth();
    tokens = FakeTokens();
    quick = QuickSignIn(sessions: sessions, device: device, tokens: tokens);
  });

  Future<QuickSignInResult> signIn() => quick.signIn(title: 't', reason: 'r');

  test('is enabled only after the owner is confirmed', () async {
    sessions.enabled = false;
    device.result = DeviceAuthResult.cancelled;
    await quick.enable(title: 't', reason: 'r');
    expect(sessions.enabled, isFalse);

    device.result = DeviceAuthResult.success;
    await quick.enable(title: 't', reason: 'r');
    expect(sessions.enabled, isTrue);
  });

  test('keeps the session only when enabled, present and writable', () async {
    sessions
      ..enabled = false
      ..session = null;
    expect(await quick.keepSession(), isFalse);
    expect(sessions.session, isNull);

    sessions.enabled = true;
    expect(await quick.keepSession(), isTrue);
    expect(sessions.session, 'r');

    sessions.saveFails = true;
    expect(await quick.keepSession(), isFalse);

    tokens.current = const TokensModel(accessToken: '', refreshToken: '');
    sessions.saveFails = false;
    expect(await quick.keepSession(), isFalse);
  });

  test('is offered only with a saved session and a way to confirm', () async {
    expect(await quick.offer(), DeviceAuthMethod.biometrics);
    device.available = null;
    expect(await quick.offer(), isNull);
    device.available = DeviceAuthMethod.faceId;
    sessions.session = null;
    expect(await quick.offer(), isNull);
  });

  test('success renews the session and stays enabled', () async {
    expect(await signIn(), QuickSignInResult.success);
    expect(tokens.refreshed, ['saved']);
    expect(tokens.saved?.refreshToken, 'r2');
    expect(sessions.session, isNull);
    expect(sessions.enabled, isTrue);
  });

  test('the token is not used until the owner is confirmed', () async {
    for (final (denied, expected) in [
      (DeviceAuthResult.cancelled, QuickSignInResult.cancelled),
      (DeviceAuthResult.lockedOut, QuickSignInResult.lockedOut),
      (DeviceAuthResult.unavailable, QuickSignInResult.unavailable),
    ]) {
      device.result = denied;
      expect(await signIn(), expected);
    }
    expect(tokens.refreshed, isEmpty);
    expect(sessions.session, 'saved');
  });

  test('temporary failures keep the session for another try', () async {
    for (final f in const <Failure>[
      NetworkFailure(),
      TimeoutFailure(),
      RateLimitFailure(message: ''),
      ApiFailure(code: ApiErrorCode.unknown, message: '', statusCode: 503),
    ]) {
      tokens.refreshFailure = f;
      expect(await signIn(), QuickSignInResult.failed, reason: '$f');
      expect(sessions.session, 'saved', reason: '$f');
    }
  });

  test('a rejected session is dropped', () async {
    for (final f in const <Failure>[
      ApiFailure(code: ApiErrorCode.unauthorized, message: '', statusCode: 401),
      NotFoundFailure(code: ApiErrorCode.unknown, message: ''),
    ]) {
      sessions.session = 'saved';
      tokens.refreshFailure = f;
      expect(await signIn(), QuickSignInResult.expired, reason: '$f');
      expect(sessions.session, isNull);
    }
  });

  test('without a session there is nothing to confirm', () async {
    sessions.session = null;
    expect(await signIn(), QuickSignInResult.expired);
    expect(device.prompts, 0);
  });

  test('an unsaved new session is reported as a failure', () async {
    tokens.saveFailure = const CacheFailure();
    expect(await signIn(), QuickSignInResult.failed);
  });

  test('a normal sign-in forgets the previous owner', () async {
    await AcceptSignInUseCase(
      tokens: tokens,
      quickSignIn: sessions,
    ).call(const TokensModel(accessToken: 'b', refreshToken: 'rb'));
    expect(tokens.saved?.refreshToken, 'rb');
    expect(sessions.enabled, isFalse);
    expect(sessions.session, isNull);
  });

  test('the store keeps the flag and the session in secure storage', () async {
    FlutterSecureStorage.setMockInitialValues({});
    const store = QuickSignInStore();
    expect(await store.isEnabled(), isFalse);
    await store.enable();
    await store.saveSession('s');
    expect(await store.isEnabled(), isTrue);
    expect(await store.savedSession(), 's');
    await store.removeSession();
    expect(await store.isEnabled(), isTrue);
    expect(await store.savedSession(), isNull);
    await store.saveSession('s');
    await store.clear();
    expect(await store.isEnabled(), isFalse);
    expect(await store.savedSession(), isNull);
  });

  test('enrolled biometrics map to what the user sees', () {
    expect(LocalDeviceAuth.methodFor([]), DeviceAuthMethod.screenLock);
    expect(
      LocalDeviceAuth.methodFor([BiometricType.face]),
      DeviceAuthMethod.faceId,
    );
    expect(
      LocalDeviceAuth.methodFor([BiometricType.fingerprint]),
      DeviceAuthMethod.touchId,
    );
    expect(
      LocalDeviceAuth.methodFor([BiometricType.weak, BiometricType.strong]),
      DeviceAuthMethod.biometrics,
    );
  });

  test('no system error counts as a confirmed owner', () {
    for (final code in LocalAuthExceptionCode.values) {
      expect(
        LocalDeviceAuth.resultFor(code),
        isNot(DeviceAuthResult.success),
        reason: code.name,
      );
    }
    expect(
      LocalDeviceAuth.resultFor(LocalAuthExceptionCode.biometricLockout),
      DeviceAuthResult.lockedOut,
    );
    expect(
      LocalDeviceAuth.resultFor(LocalAuthExceptionCode.userCanceled),
      DeviceAuthResult.cancelled,
    );
  });
}
