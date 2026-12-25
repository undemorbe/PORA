import AppIntents
import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Кнопка «Куплено» на Live Activity (iOS 17+). Файл входит в оба target'а:
/// система выполняет LiveActivityIntent в процессе приложения.
@available(iOS 17.0, *)
struct MarkBoughtIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Mark bought"
    static var isDiscoverable = false

    @Parameter(title: "itemId")
    var itemId: String

    init() {}
    init(itemId: String) { self.itemId = itemId }

    func perform() async throws -> some IntentResult {
        PendingBought.add(itemId)
        for activity in Activity<PoraActivityAttributes>.activities
        where activity.attributes.itemId == itemId {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }
}
#endif
