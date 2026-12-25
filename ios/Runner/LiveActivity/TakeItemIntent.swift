import AppIntents
import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Кнопка «Взято» в походе (iOS 17+): товар — в очередь, экран блокировки —
/// сразу к следующему, не дожидаясь приложения. Файл входит в оба target'а.
@available(iOS 17.0, *)
struct TakeItemIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Take item"
    static var isDiscoverable = false

    @Parameter(title: "itemId")
    var itemId: String

    init() {}
    init(itemId: String) { self.itemId = itemId }

    func perform() async throws -> some IntentResult {
        PendingBought.add(itemId)
        for activity in Activity<ShoppingTripAttributes>.activities {
            var state = activity.content.state
            // Второе нажатие подряд не должно «взять» следующий товар.
            guard state.items.first?.id == itemId else { continue }
            state.takeCurrent()
            let content = ActivityContent(state: state, staleDate: nil)
            // Показать больше нечего: всё взято либо остаток знает только
            // приложение.
            if state.items.isEmpty {
                await activity.end(content, dismissalPolicy: .immediate)
            } else {
                await activity.update(content)
            }
        }
        return .result()
    }
}
#endif
