import Foundation

#if canImport(ActivityKit)
import ActivityKit

/// Поход в магазин. Формат JSON — `ShoppingTrip` в Dart; подписи приходят уже
/// переведёнными. Файл входит в оба target'а.
@available(iOS 16.1, *)
struct ShoppingTripAttributes: ActivityAttributes {
    struct Item: Codable, Hashable {
        let id: String
        let name: String
        let amount: String
        let face: ProductFace
    }

    struct Labels: Codable, Hashable {
        let take: String
        let next: String
        /// «Всё куплено» — последний кадр похода.
        let done: String
    }

    struct ContentState: Codable, Hashable {
        var total: Int
        var left: Int
        /// Начало очереди, первый — текущий. Может быть короче `left`.
        var items: [Item]
        /// Товар, который был текущим до этого: его грань куба уходит с экрана.
        /// Dart его не присылает — см. `following`.
        var previous: Item?

        var done: Int { max(total - left, 0) }

        var isFinished: Bool { left == 0 }

        mutating func takeCurrent() {
            guard !items.isEmpty else { return }
            previous = items.removeFirst()
            left = max(left - 1, 0)
        }

        /// Новое состояние из приложения с памятью о том, что было на экране.
        func following(_ shown: ContentState) -> ContentState {
            var state = self
            let leaving =
                shown.items.first?.id == items.first?.id ? shown.previous : shown.items.first
            // Товар снова на очереди — у него уже есть своя грань.
            state.previous = items.prefix(2).contains { $0.id == leaving?.id } ? nil : leaving
            return state
        }
    }

    let listId: String
    let listName: String
    let labels: Labels
}
#endif
