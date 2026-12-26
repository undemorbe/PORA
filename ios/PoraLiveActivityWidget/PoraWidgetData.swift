import Foundation

/// Снапшот виджета: данные и локализованные строки пишет Dart
/// (`HomeWidgetService.encode`) в App Group.
struct PoraWidgetData: Codable {
    struct Product: Codable, Identifiable {
        let id: String
        let name: String
    }

    struct List: Codable, Identifiable {
        let id: String
        let name: String
        /// nil — снапшот прошлой версии приложения.
        var left: Int?
        var products: [Product]?
    }

    var empty = ""
    var lists: [List] = []

    var left: Int { lists.reduce(0) { $0 + ($1.left ?? 0) } }

    private static let key = "pora_widget"

    static func load() -> PoraWidgetData {
        guard let json = PoraAppGroup.defaults?.string(forKey: key),
              let data = try? JSONDecoder().decode(PoraWidgetData.self, from: Data(json.utf8))
        else { return PoraWidgetData() }
        return data
    }

    /// Убирает отмеченный товар, не дожидаясь приложения.
    static func check(_ itemId: String) {
        var data = load()
        for i in data.lists.indices {
            guard let at = data.lists[i].products?.firstIndex(where: { $0.id == itemId })
            else { continue }
            data.lists[i].products?.remove(at: at)
            data.lists[i].left = data.lists[i].left.map { max($0 - 1, 0) }
        }
        guard let json = try? JSONEncoder().encode(data) else { return }
        PoraAppGroup.defaults?.set(String(decoding: json, as: UTF8.self), forKey: key)
    }

    /// Для заглушки: система показывает её размытой.
    static let sample = PoraWidgetData(lists: [
        List(
            id: "1", name: "Pora", left: 3,
            products: ["Milk", "Bread", "Apples"].map { Product(id: $0, name: $0) })
    ])
}
