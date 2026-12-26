import AudioToolbox
import Flutter

/// Звуки интерфейса из Flutter-ассетов (`NativeSoundPlayer` в Dart).
/// System Sound Services: молчат в беззвучном режиме, не прерывают музыку.
final class InterfaceSounds {
  static let shared = InterfaceSounds()

  private var channel: FlutterMethodChannel?
  private var ids: [String: SystemSoundID] = [:]

  func register(with registrar: FlutterPluginRegistrar) {
    channel = FlutterMethodChannel(
      name: "pora/sounds", binaryMessenger: registrar.messenger())
    channel?.setMethodCallHandler { [weak self] call, result in
      guard call.method == "play", let asset = call.arguments as? String else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let id = self?.soundID(key: registrar.lookupKey(forAsset: asset)) else {
        result(FlutterError(code: "sound", message: "Cannot load", details: asset))
        return
      }
      AudioServicesPlaySystemSound(id)
      result(nil)
    }
  }

  private func soundID(key: String) -> SystemSoundID? {
    if let id = ids[key] { return id }
    guard let url = Bundle.main.url(forResource: key, withExtension: nil) else { return nil }
    var id: SystemSoundID = 0
    guard AudioServicesCreateSystemSoundID(url as CFURL, &id) == kAudioServicesNoError else {
      return nil
    }
    ids[key] = id
    return id
  }
}
