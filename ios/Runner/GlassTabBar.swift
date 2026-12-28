import Flutter
import UIKit

/// `GlassTabBar` в Dart: системная панель вкладок. На iOS 26 и новее система
/// сама рисует её из Liquid Glass.
final class GlassTabBarFactory: NSObject, FlutterPlatformViewFactory {
  static let viewType = "pora/glass_tab_bar"

  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    GlassTabBarView(frame: frame, viewId: viewId, arguments: args, messenger: messenger)
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
}

private final class GlassTabBarView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let bar: UITabBar
  private let channel: FlutterMethodChannel
  private var titles: [String] = []

  init(frame: CGRect, viewId: Int64, arguments: Any?, messenger: FlutterBinaryMessenger) {
    bar = UITabBar(frame: frame)
    channel = FlutterMethodChannel(
      name: "\(GlassTabBarFactory.viewType)/\(viewId)", binaryMessenger: messenger)
    super.init()
    bar.delegate = self
    channel.setMethodCallHandler { [weak self] call, result in
      guard call.method == "update" else {
        result(FlutterMethodNotImplemented)
        return
      }
      self?.apply(call.arguments)
      result(nil)
    }
    apply(arguments)
  }

  deinit {
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView { bar }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    channel.invokeMethod("selected", arguments: item.tag)
  }

  private func apply(_ arguments: Any?) {
    guard let params = arguments as? [String: Any],
      let labels = params["labels"] as? [String],
      let symbols = params["symbols"] as? [String],
      labels.count == symbols.count
    else { return }

    bar.overrideUserInterfaceStyle = params["dark"] as? Bool == true ? .dark : .light
    if let argb = (params["tint"] as? NSNumber)?.uint32Value {
      bar.tintColor = UIColor(argb: argb)
    }
    if labels != titles {
      titles = labels
      bar.setItems(Self.items(labels: labels, symbols: symbols), animated: false)
    }
    if let selected = params["selected"] as? Int, let items = bar.items,
      items.indices.contains(selected), bar.selectedItem !== items[selected]
    {
      bar.selectedItem = items[selected]
    }
  }

  private static func items(labels: [String], symbols: [String]) -> [UITabBarItem] {
    zip(labels, symbols).enumerated().map { index, tab in
      let item = UITabBarItem(title: tab.0, image: UIImage(systemName: tab.1), tag: index)
      item.selectedImage = UIImage(systemName: "\(tab.1).fill")
      return item
    }
  }
}

extension UIColor {
  fileprivate convenience init(argb: UInt32) {
    self.init(
      red: CGFloat((argb >> 16) & 0xFF) / 255,
      green: CGFloat((argb >> 8) & 0xFF) / 255,
      blue: CGFloat(argb & 0xFF) / 255,
      alpha: CGFloat((argb >> 24) & 0xFF) / 255
    )
  }
}
