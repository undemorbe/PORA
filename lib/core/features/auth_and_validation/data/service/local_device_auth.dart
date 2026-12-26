import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';
import 'package:pora/core/internal/logging/logger.dart';

/// [DeviceAuth] поверх системного окна: Face ID, Touch ID, BiometricPrompt.
/// Если биометрии нет или она не сработала, система предлагает код экрана.
class LocalDeviceAuth implements DeviceAuth {
  LocalDeviceAuth([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthMethod?> method() async {
    try {
      if (!await _auth.isDeviceSupported()) return null;
      return methodFor(await _auth.getAvailableBiometrics());
    } on LocalAuthException catch (e) {
      Logger.talker.warning('device auth: ${e.code.name}');
      return null;
    } on PlatformException catch (e) {
      Logger.talker.warning('device auth: ${e.code}');
      return null;
    } on MissingPluginException {
      return null; // платформа без плагина
    }
  }

  @override
  Future<DeviceAuthResult> confirm({
    required String title,
    required String reason,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        authMessages: [AndroidAuthMessages(signInTitle: title)],
      );
      return ok ? DeviceAuthResult.success : DeviceAuthResult.cancelled;
    } on LocalAuthException catch (e) {
      return resultFor(e.code);
    } on PlatformException catch (e) {
      Logger.talker.warning('device auth: ${e.code}');
      return DeviceAuthResult.unavailable;
    } on MissingPluginException {
      return DeviceAuthResult.unavailable;
    }
  }

  @visibleForTesting
  static DeviceAuthMethod methodFor(List<BiometricType> enrolled) {
    if (enrolled.isEmpty) return DeviceAuthMethod.screenLock;
    if (enrolled.contains(BiometricType.face)) return DeviceAuthMethod.faceId;
    if (enrolled.contains(BiometricType.fingerprint)) {
      return DeviceAuthMethod.touchId;
    }
    return DeviceAuthMethod.biometrics;
  }

  @visibleForTesting
  static DeviceAuthResult resultFor(LocalAuthExceptionCode code) =>
      switch (code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout ||
        LocalAuthExceptionCode.authInProgress ||
        LocalAuthExceptionCode.userRequestedFallback =>
          DeviceAuthResult.cancelled,
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout => DeviceAuthResult.lockedOut,
        _ => DeviceAuthResult.unavailable,
      };
}
