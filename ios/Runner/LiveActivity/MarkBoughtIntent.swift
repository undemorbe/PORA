import AppIntents
import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Кнопка «Куплено» на Live Activity (iOS 17+). Товар кладётся в очередь App
/// Group — её разбирает Dart (`PendingBoughtQueue`) при открытии приложения.
/// Файл входит в оба target'а: система выполняет LiveActivityIntent в процессе
/// приложения.
@available(iOS 17.0, *)
struct MarkBoughtIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Mark bought"
    static var isDiscoverable = false

    @Parameter(title: "itemId")
    var itemId: String

    init() {}
    init(itemId: String) { self.itemId = itemId }

    func perform() async throws -> some IntentResult {
        let key = "pora_pending_bought"
        if let defaults = UserDefaults(suiteName: "group.com.boris.pora") {
            var ids = (defaults.string(forKey: key) ?? "")
                .split(separator: "\n").map(String.init)
            if !ids.contains(itemId) {
                ids.append(itemId)
                defaults.set(ids.joined(separator: "\n"), forKey: key)
            }
        }
        for activity in Activity<PoraActivityAttributes>.activities
        where activity.attributes.itemId == itemId {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }
}
#endif
