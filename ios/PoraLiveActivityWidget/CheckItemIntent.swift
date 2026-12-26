import AppIntents

/// Отметка товара в виджете (iOS 17+). Выполняется в процессе extension;
/// после неё система сама перерисовывает виджет.
@available(iOS 17.0, *)
struct CheckItemIntent: AppIntent {
    static var title: LocalizedStringResource = "Mark bought"
    static var isDiscoverable = false

    @Parameter(title: "itemId")
    var itemId: String

    init() {}
    init(itemId: String) { self.itemId = itemId }

    func perform() async throws -> some IntentResult {
        PendingBought.add(itemId)
        PoraWidgetData.check(itemId)
        return .result()
    }
}
