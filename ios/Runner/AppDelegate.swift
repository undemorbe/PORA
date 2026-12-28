import Flutter
import UIKit
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Кнопки уведомлений обрабатывает фоновый изолят — ему нужны плагины.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // Каналы pora/live_activity и pora/pending_bought.
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PoraLiveActivity") {
      LiveActivityManager.shared.register(with: registrar.messenger())
      PendingBoughtNotifier.shared.register(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PoraSounds") {
      InterfaceSounds.shared.register(with: registrar)
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PoraScreen") {
      registerKeepScreenOn(with: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PoraGlassTabBar") {
      registrar.register(
        GlassTabBarFactory(messenger: registrar.messenger()),
        withId: GlassTabBarFactory.viewType)
    }
  }

  /// `KeepScreenOn` в Dart.
  private func registerKeepScreenOn(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "pora/screen", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "keepOn", let on = call.arguments as? Bool else {
        result(FlutterMethodNotImplemented)
        return
      }
      UIApplication.shared.isIdleTimerDisabled = on
      result(nil)
    }
  }
}
