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

    @MainActor
    func perform() async throws -> some IntentResult {
        // Второе нажатие подряд не должно «взять» следующий товар.
        let trips = Activity<ShoppingTripAttributes>.activities
            .filter { $0.content.state.items.first?.id == itemId }
            .map { trip in
                var state = trip.content.state
                state.takeCurrent()
                return (trip, state)
            }
        for (trip, state) in trips where state.isFinished { ActivityFinale.begin(trip.id) }
        TakenItems.current.take(itemId)
        PendingBought.add(itemId)
        for (trip, state) in trips { await show(state, on: trip) }
        return .result()
    }

    @MainActor
    private func show(
        _ state: ShoppingTripAttributes.ContentState, on trip: Activity<ShoppingTripAttributes>
    ) async {
        let content = ActivityContent(state: state, staleDate: nil)
        if state.isFinished {
            await trip.update(content)
            await ActivityFinale.hold(trip.id)
            // Пока шёл финал, в список могли что-то добавить.
            guard trip.content.state.isFinished else { return }
        } else if !state.items.isEmpty {
            return await trip.update(content)
        }
        // Всё взято либо остаток знает только приложение.
        await trip.end(content, dismissalPolicy: .immediate)
    }
}
#endif
