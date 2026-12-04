import SwiftUI
import WidgetKit

/// Виджет домашнего экрана. Данные и локализованные строки пишет Dart
/// (`HomeWidgetService`) в App Group, ключ `pora_widget`.
struct PoraWidgetData: Decodable {
    struct List: Decodable, Identifiable {
        let id: String
        let name: String
        let items: String
    }

    var empty = ""
    var lists: [List] = []

    static func load() -> PoraWidgetData {
        let defaults = UserDefaults(suiteName: "group.com.boris.pora")
        guard let json = defaults?.string(forKey: "pora_widget"),
              let data = try? JSONDecoder().decode(PoraWidgetData.self, from: Data(json.utf8))
        else { return PoraWidgetData() }
        return data
    }
}

struct PoraWidgetEntry: TimelineEntry {
    let date: Date
    let data: PoraWidgetData
}

struct PoraWidgetTimeline: TimelineProvider {
    func placeholder(in context: Context) -> PoraWidgetEntry {
        PoraWidgetEntry(date: Date(), data: PoraWidgetData())
    }

    func getSnapshot(in context: Context, completion: @escaping (PoraWidgetEntry) -> Void) {
        completion(PoraWidgetEntry(date: Date(), data: .load()))
    }

    // Обновления толкает приложение (HomeWidget.updateWidget).
    func getTimeline(
        in context: Context, completion: @escaping (Timeline<PoraWidgetEntry>) -> Void
    ) {
        completion(
            Timeline(entries: [PoraWidgetEntry(date: Date(), data: .load())], policy: .never))
    }
}

struct PoraHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PoraHomeWidget", provider: PoraWidgetTimeline()) {
            PoraHomeWidgetView(data: $0.data)
        }
        .configurationDisplayName("Pora")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

private struct PoraHomeWidgetView: View {
    let data: PoraWidgetData

    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var scheme

    private var background: Color {
        scheme == .dark
            ? Color(red: 0.133, green: 0.110, blue: 0.086)
            : Color(red: 0.984, green: 0.961, blue: 0.925)
    }

    private var accent: Color {
        scheme == .dark
            ? Color(red: 0.910, green: 0.537, blue: 0.424)
            : Color(red: 0.761, green: 0.333, blue: 0.231)
    }

    var body: some View {
        let content = VStack(alignment: .leading, spacing: 6) {
            Text("Pora").font(.headline).foregroundColor(accent)
            if data.lists.isEmpty {
                Text(data.empty).font(.footnote).foregroundColor(.secondary)
            }
            ForEach(data.lists.prefix(3)) { list in
                // systemSmall не поддерживает Link — там работает widgetURL.
                if family == .systemSmall {
                    row(list)
                } else {
                    Link(destination: url(list.id)) { row(list) }
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(url(nil))

        if #available(iOS 17.0, *) {
            content.containerBackground(background, for: .widget)
        } else {
            content.padding().background(background)
        }
    }

    private func row(_ list: PoraWidgetData.List) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(list.name).font(.subheadline.weight(.semibold)).foregroundColor(.primary)
            if !list.items.isEmpty {
                Text(list.items).font(.caption).foregroundColor(.secondary)
            }
        }
        .lineLimit(1)
    }

    /// `homeWidget` — метка, по которой плагин home_widget узнаёт свои ссылки.
    private func url(_ listId: String?) -> URL {
        var parts = URLComponents()
        parts.scheme = "pora"
        parts.host = "widget"
        parts.queryItems = [URLQueryItem(name: "homeWidget", value: nil)]
        if let listId { parts.queryItems?.append(URLQueryItem(name: "list-id", value: listId)) }
        return parts.url!
    }
}
