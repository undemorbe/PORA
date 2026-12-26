import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

/// Поход в магазин: экран блокировки и Dynamic Island.
@available(iOS 16.1, *)
struct ShoppingTripWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ShoppingTripAttributes.self) { context in
            TripView(trip: context.attributes, state: context.state, cube: 60)
                .padding(16)
                .activityBackgroundTint(PoraPalette.activityBackground)
                .activitySystemActionForegroundColor(PoraPalette.activityInk)
                .widgetURL(PoraLink.list(context.attributes.listId))
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "cart.fill")
                        .foregroundColor(PoraPalette.activityMuted)
                        .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TripCounter(state: state).padding(.trailing, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    // Скругление островка срезает края.
                    TripView(trip: context.attributes, state: state, cube: 52, showsCounter: false)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 4)
                }
            } compactLeading: {
                TripCube(state: state, size: 24)
            } compactTrailing: {
                TripCounter(state: state, showsIcon: false)
            } minimal: {
                TripCube(state: state, size: 24)
            }
            .widgetURL(PoraLink.list(context.attributes.listId))
            .keylineTint(PoraPalette.activityAccent)
        }
    }
}

/// Сверху — что взять сейчас, ниже — сколько уже взято и что дальше.
@available(iOS 16.1, *)
private struct TripView: View {
    let trip: ShoppingTripAttributes
    let state: ShoppingTripAttributes.ContentState
    let cube: CGFloat
    var showsCounter = true

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                TripCube(state: state, size: cube)
                TripCurrent(trip: trip, state: state)
                    .frame(maxWidth: .infinity, minHeight: cube, alignment: .leading)
                    .clipped()
                // Кнопки в Live Activity — с iOS 17.
                if #available(iOS 17.0, *), let current = state.items.first {
                    PoraActionButton(
                        intent: TakeItemIntent(itemId: current.id), label: trip.labels.take)
                }
            }
            TripProgress(state: state)
            HStack(spacing: 8) {
                TripNext(trip: trip, state: state)
                Spacer(minLength: 0)
                if showsCounter { TripCounter(state: state) }
            }
            .font(.footnote)
        }
    }
}

@available(iOS 16.1, *)
private struct TripCube: View {
    let state: ShoppingTripAttributes.ContentState
    let size: CGFloat

    var body: some View {
        ProductCube(sides: sides, size: size)
    }

    private var sides: [CubeSide] {
        let previous = state.previous.map { CubeSide(id: $0.id, face: $0.face, turn: -1) }
        var ahead = state.items.prefix(2).enumerated().map { turn, item in
            CubeSide(id: item.id, face: item.face, turn: turn)
        }
        if ahead.count < 2, state.left <= 1 {
            ahead.append(CubeSide(id: CubeSide.finishedId, face: nil, turn: ahead.count))
        }
        return [previous].compactMap { $0 } + ahead
    }
}

/// Название и количество текущего товара.
@available(iOS 16.1, *)
private struct TripCurrent: View {
    let trip: ShoppingTripAttributes
    let state: ShoppingTripAttributes.ContentState

    var body: some View {
        let current = state.items.first
        VStack(alignment: .leading, spacing: 2) {
            Text(current?.name ?? trip.labels.done)
                .font(.title3.weight(.semibold))
                .foregroundColor(PoraPalette.activityInk)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
            if let current, !current.amount.isEmpty {
                Text(current.amount)
                    .font(.subheadline)
                    .foregroundColor(PoraPalette.activityMuted)
                    .lineLimit(1)
            }
        }
        .id(current?.id)
        .transition(.push(from: .bottom))
        .animation(ActivityMotion.roll, value: current?.id)
    }
}

/// «Дальше: Яблоки»; последнему товару — название списка.
@available(iOS 16.1, *)
private struct TripNext: View {
    let trip: ShoppingTripAttributes
    let state: ShoppingTripAttributes.ContentState

    var body: some View {
        let next = state.items.dropFirst().first
        Text(next.map { "\(trip.labels.next): \($0.name)" } ?? trip.listName)
            .foregroundColor(PoraPalette.activityMuted)
            .lineLimit(1)
    }
}

/// Сколько уже взято: «✓ 2/6».
@available(iOS 16.1, *)
private struct TripCounter: View {
    let state: ShoppingTripAttributes.ContentState
    var showsIcon = true

    var body: some View {
        HStack(spacing: 4) {
            if showsIcon { Image(systemName: "checkmark").font(.footnote.weight(.bold)) }
            Text("\(state.done)/\(state.total)")
                .fontWeight(.semibold)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(ActivityMotion.fill, value: state.done)
        }
        .foregroundColor(PoraPalette.activityAccent)
    }
}

/// Деление на товар; когда делений слишком много — сплошная полоса.
@available(iOS 16.1, *)
private struct TripProgress: View {
    let state: ShoppingTripAttributes.ContentState

    private static let maxSegments = 12

    var body: some View {
        HStack(spacing: 4) {
            if state.total <= Self.maxSegments {
                ForEach(0..<max(state.total, 1), id: \.self) { index in
                    segment(filled: index < state.done ? 1 : 0)
                }
            } else {
                segment(filled: CGFloat(state.done) / CGFloat(state.total))
            }
        }
        .frame(height: 6)
        .animation(ActivityMotion.fill, value: state.done)
        .accessibilityHidden(true)
    }

    private func segment(filled: CGFloat) -> some View {
        Capsule().fill(PoraPalette.activityTrack)
            .overlay(
                Rectangle().fill(PoraPalette.activityAccent)
                    .scaleEffect(x: filled, anchor: .leading))
            .clipShape(Capsule())
    }
}

@available(iOS 17.0, *)
struct PoraActionButton<Action: AppIntent>: View {
    let intent: Action
    let label: String

    var body: some View {
        Button(intent: intent) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(PoraPalette.activityOnAccent)
                .lineLimit(1)
                .fixedSize()
                .padding(.vertical, 5)
        }
        .tint(PoraPalette.activityAccent)
        .buttonStyle(.borderedProminent)
    }
}
