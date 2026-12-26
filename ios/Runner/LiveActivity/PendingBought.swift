import Foundation

/// Хранилище, общее у приложения и widget-extension.
enum PoraAppGroup {
    static let defaults = UserDefaults(suiteName: "group.com.boris.pora")
}

/// «Куплено» вне приложения. Очередь разбирает Dart (`PendingBoughtQueue`):
/// id через `\n`, тот же формат у `PendingBought.kt`.
enum PendingBought {
    static let key = "pora_pending_bought"

    static func add(_ itemId: String) {
        guard let defaults = PoraAppGroup.defaults else { return }
        var ids = (defaults.string(forKey: key) ?? "")
            .split(separator: "\n").map(String.init)
        guard !ids.contains(itemId) else { return }
        ids.append(itemId)
        defaults.set(ids.joined(separator: "\n"), forKey: key)
    }
}
