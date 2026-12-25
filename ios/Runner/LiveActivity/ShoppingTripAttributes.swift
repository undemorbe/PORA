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
    }

    struct Labels: Codable, Hashable {
        let take: String
        let next: String
    }

    struct ContentState: Codable, Hashable {
        var total: Int
        var left: Int
        /// Начало очереди, первый — текущий. Может быть короче `left`.
        var items: [Item]

        var done: Int { max(total - left, 0) }

        mutating func takeCurrent() {
            guard !items.isEmpty else { return }
            items.removeFirst()
            left = max(left - 1, 0)
        }
    }

    let listId: String
    let listName: String
    let labels: Labels
}
#endif
