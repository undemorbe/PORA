/// Чем устройство умеет подтвердить владельца.
enum DeviceAuthMethod {
  faceId,
  touchId,

  /// Android не сообщает, отпечаток это или лицо.
  biometrics,

  /// Биометрии нет, но есть код, PIN или графический ключ.
  screenLock,
}

enum DeviceAuthResult { success, cancelled, lockedOut, unavailable }

/// Системная проверка владельца устройства.
abstract class DeviceAuth {
  /// `null` — на устройстве нет ни биометрии, ни блокировки экрана.
  Future<DeviceAuthMethod?> method();

  /// [title] видно только на Android, [reason] — везде.
  Future<DeviceAuthResult> confirm({
    required String title,
    required String reason,
  });
}
