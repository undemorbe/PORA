import 'package:flutter/services.dart';
import 'package:pora/core/internal/logging/logger.dart';

/// Не даёт экрану погаснуть: `MainActivity` на Android, `AppDelegate` на iOS.
abstract final class KeepScreenOn {
  static const channel = MethodChannel('pora/screen');

  static Future<void> set(bool on) async {
    try {
      await channel.invokeMethod<void>('keepOn', on);
    } on MissingPluginException {
      // Платформа без канала (web, desktop, тесты).
    } on PlatformException catch (e, s) {
      Logger.talker.warning('Keep screen on failed', e, s);
    }
  }
}
