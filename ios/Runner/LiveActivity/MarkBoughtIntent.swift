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

    @MainActor
    func perform() async throws -> some IntentResult {
        let reminders = Activity<PoraActivityAttributes>.activities
            .filter { $0.attributes.itemId == itemId }
        for reminder in reminders { ActivityFinale.begin(reminder.id) }
        PendingBought.add(itemId)
        for reminder in reminders {
            await reminder.update(ActivityContent(state: .init(bought: true), staleDate: nil))
            await ActivityFinale.hold(reminder.id)
            await reminder.end(nil, dismissalPolicy: .immediate)
        }
        return .result()
    }
}
#endif
