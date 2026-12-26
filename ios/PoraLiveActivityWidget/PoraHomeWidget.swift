import AppIntents
import SwiftUI
import WidgetKit

struct PoraWidgetEntry: TimelineEntry {
    let date: Date
    let data: PoraWidgetData
}

struct PoraWidgetTimeline: TimelineProvider {
    func placeholder(in context: Context) -> PoraWidgetEntry {
        PoraWidgetEntry(date: Date(), data: .sample)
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

/// Виджет домашнего экрана и экрана блокировки: что осталось купить.
struct PoraHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "PoraHomeWidget", provider: PoraWidgetTimeline()) {
            PoraHomeWidgetView(data: $0.data)
        }
        .configurationDisplayName("Pora")
        .supportedFamilies([
            .systemSmall, .systemMedium, .systemLarge,
            .accessoryCircular, .accessoryRectangular, .accessoryInline,
        ])
    }
}

private struct PoraHomeWidgetView: View {
    let data: PoraWidgetData

    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular: circular.widgetBackground(.clear)
        case .accessoryRectangular: rectangular.widgetBackground(.clear)
        case .accessoryInline: inline.widgetBackground(.clear)
        default:
            home
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .widgetURL(PoraLink.list(family == .systemSmall ? data.lists.first?.id : nil))
                .widgetBackground(PoraPalette.background, padded: true)
        }
    }

    // MARK: - Домашний экран

    @ViewBuilder private var home: some View {
        if data.lists.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Pora").font(.headline).foregroundColor(PoraPalette.accent)
                Text(data.empty).font(.footnote).foregroundColor(PoraPalette.muted)
            }
        } else {
            switch family {
            case .systemMedium:
                HStack(alignment: .top, spacing: 16) { lists(2, items: 4) }
            case .systemLarge:
                let count = min(data.lists.count, 3)
                VStack(alignment: .leading, spacing: 12) { lists(3, items: [11, 5, 3][count - 1]) }
            default:
                lists(1, items: 4)
            }
        }
    }

    private func lists(_ count: Int, items: Int) -> some View {
        ForEach(data.lists.prefix(count)) { list in
            ListBlock(list: list, maxItems: items, linked: family != .systemSmall)
        }
    }

    // MARK: - Экран блокировки

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            VStack(spacing: 0) {
                Image(systemName: "cart.fill").font(.caption)
                Text("\(data.left)").font(.headline).monospacedDigit()
            }
        }
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let list = data.lists.first {
                HStack(spacing: 4) {
                    Image(systemName: "cart.fill")
                    Text(list.name)
                    if let left = list.left { Text("\(left)").monospacedDigit() }
                }
                .font(.headline)
                .widgetAccentable()
                ForEach((list.products ?? []).prefix(2)) { Text($0.name) }
            } else {
                Text(data.empty)
            }
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(PoraLink.list(data.lists.first?.id))
    }

    private var inline: some View {
        Label(
            data.lists.first.map { list in "\(list.name) \(list.left.map(String.init) ?? "")" }
                ?? "Pora",
            systemImage: "cart.fill")
    }
}

/// Список: название, сколько осталось и первые товары с кнопками.
private struct ListBlock: View {
    let list: PoraWidgetData.List
    let maxItems: Int
    /// systemSmall не поддерживает Link — там работает widgetURL.
    let linked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if linked {
                Link(destination: PoraLink.list(list.id)) { header }
            } else {
                header
            }
            ForEach((list.products ?? []).prefix(maxItems)) { ProductRow(product: $0) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var header: some View {
        HStack(spacing: 4) {
            Text(list.name).foregroundColor(PoraPalette.ink)
            Spacer(minLength: 4)
            if list.left == 0 {
                Image(systemName: "checkmark").foregroundColor(PoraPalette.accent)
            } else if let left = list.left {
                Text("\(left)").monospacedDigit().foregroundColor(PoraPalette.accent)
            }
        }
        .font(.subheadline.weight(.semibold))
        .lineLimit(1)
    }
}

private struct ProductRow: View {
    let product: PoraWidgetData.Product

    var body: some View {
        // Кнопки в виджетах — с iOS 17.
        if #available(iOS 17.0, *) {
            Button(intent: CheckItemIntent(itemId: product.id)) {
                HStack(spacing: 6) {
                    Image(systemName: "circle").foregroundColor(PoraPalette.muted)
                    name
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        } else {
            name
        }
    }

    private var name: some View {
        Text(product.name).font(.footnote).foregroundColor(PoraPalette.ink).lineLimit(1)
    }
}

private extension View {
    /// iOS 17+ рисует фон (и поля) сама система; раньше — мы.
    @ViewBuilder func widgetBackground(_ color: Color, padded: Bool = false) -> some View {
        if #available(iOS 17.0, *) {
            containerBackground(color, for: .widget)
        } else if padded {
            padding().background(color)
        } else {
            self
        }
    }
}
