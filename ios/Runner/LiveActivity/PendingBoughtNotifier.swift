import Flutter
import Foundation

/// Говорит Dart, что в `PendingBought` что-то появилось. KVO, потому что
/// кнопка виджета пишет туда из процесса extension.
final class PendingBoughtNotifier: NSObject {
    static let shared = PendingBoughtNotifier()

    private var channel: FlutterMethodChannel?

    func register(with messenger: FlutterBinaryMessenger) {
        let observing = channel != nil
        channel = FlutterMethodChannel(
            name: "pora/pending_bought", binaryMessenger: messenger)
        if !observing {
            PoraAppGroup.defaults?.addObserver(
                self, forKeyPath: PendingBought.key, options: .new, context: nil)
        }
    }

    override func observeValue(
        forKeyPath keyPath: String?, of object: Any?,
        change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?
    ) {
        guard let ids = change?[.newKey] as? String, !ids.isEmpty else { return }
        DispatchQueue.main.async { self.channel?.invokeMethod("changed", arguments: nil) }
    }
}
