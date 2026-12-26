import 'package:pora/core/features/auth_and_validation/domain/repository/quick_sign_in_repository.dart';
import 'package:pora/core/features/auth_and_validation/domain/service/device_auth.dart';

class FakeQuickSignInRepository implements QuickSignInRepository {
  FakeQuickSignInRepository({this.enabled = false, this.session});

  bool enabled;
  String? session;
  bool saveFails = false;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> enable() async => enabled = true;

  @override
  Future<String?> savedSession() async => session;

  @override
  Future<void> saveSession(String refreshToken) async {
    if (saveFails) throw Exception('storage is broken');
    session = refreshToken;
  }

  @override
  Future<void> removeSession() async => session = null;

  @override
  Future<void> clear() async {
    enabled = false;
    session = null;
  }
}

class FakeDeviceAuth implements DeviceAuth {
  FakeDeviceAuth({
    this.available = DeviceAuthMethod.biometrics,
    this.result = DeviceAuthResult.success,
  });

  DeviceAuthMethod? available;
  DeviceAuthResult result;
  int prompts = 0;

  @override
  Future<DeviceAuthMethod?> method() async => available;

  @override
  Future<DeviceAuthResult> confirm({
    required String title,
    required String reason,
  }) async {
    prompts++;
    return result;
  }
}
