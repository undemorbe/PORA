import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

/// Поход в магазин: экран блокировки и Dynamic Island.
@available(iOS 16.1, *)
struct ShoppingTripWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ShoppingTripAttributes.self) { context in
            TripLockScreenView(trip: context.attributes, state: context.state)
                .padding()
                .activityBackgroundTint(PoraPalette.activityBackground)
                .activitySystemActionForegroundColor(PoraPalette.activityInk)
                .widgetURL(PoraLink.list(context.attributes.listId))
        } dynamicIsland: { context in
            let state = context.state
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "cart.fill")
                        .font(.title3)
                        .foregroundColor(PoraPalette.activityAccent)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    TripCounter(state: state)
                        .foregroundColor(PoraPalette.activityAccent)
                        .padding(.trailing, 4)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.listName)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 10) {
                        TripCurrentRow(
                            trip: context.attributes, state: state,
                            ink: PoraPalette.activityInk, muted: PoraPalette.activityMuted,
                            accent: PoraPalette.activityAccent, onAccent: PoraPalette.activityOnAccent)
                        // Скругление островка срезает края полоски.
                        TripProgress(state: state, accent: PoraPalette.activityAccent)
                            .padding(.horizontal, 12)
                            .padding(.bottom, 4)
                    }
                }
            } compactLeading: {
                Image(systemName: "cart.fill").foregroundColor(PoraPalette.activityAccent)
            } compactTrailing: {
                TripCounter(state: state).foregroundColor(PoraPalette.activityAccent)
            } minimal: {
                Text("\(state.left)")
                    .monospacedDigit()
                    .foregroundColor(PoraPalette.activityAccent)
            }
            .widgetURL(PoraLink.list(context.attributes.listId))
            .keylineTint(PoraPalette.activityAccent)
        }
    }
}

@available(iOS 16.1, *)
private struct TripLockScreenView: View {
    let trip: ShoppingTripAttributes
    let state: ShoppingTripAttributes.ContentState

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "cart.fill").foregroundColor(PoraPalette.activityAccent)
                Text(trip.listName).foregroundColor(PoraPalette.activityMuted).lineLimit(1)
                Spacer(minLength: 8)
                TripCounter(state: state).foregroundColor(PoraPalette.activityMuted)
            }
            .font(.subheadline)
            TripCurrentRow(
                trip: trip, state: state,
                ink: PoraPalette.activityInk, muted: PoraPalette.activityMuted,
                accent: PoraPalette.activityAccent, onAccent: PoraPalette.activityOnAccent)
            TripProgress(state: state, accent: PoraPalette.activityAccent)
        }
    }
}

/// Текущий товар, следующий и кнопка «Взято».
@available(iOS 16.1, *)
private struct TripCurrentRow: View {
    let trip: ShoppingTripAttributes
    let state: ShoppingTripAttributes.ContentState
    let ink: Color
    let muted: Color
    let accent: Color
    let onAccent: Color

    var body: some View {
        if let current = state.items.first {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(current.name).font(.title3.weight(.semibold)).foregroundColor(ink)
                        if !current.amount.isEmpty {
                            Text(current.amount).font(.subheadline).foregroundColor(muted)
                                .layoutPriority(1)
                        }
                    }
                    if state.items.count > 1 {
                        Text("\(trip.labels.next): \(state.items[1].name)")
                            .font(.footnote).foregroundColor(muted)
                    }
                }
                .lineLimit(1)
                Spacer(minLength: 0)
                // Кнопки в Live Activity — с iOS 17.
                if #available(iOS 17.0, *) {
                    PoraActionButton(
                        intent: TakeItemIntent(itemId: current.id), label: trip.labels.take,
                        accent: accent, onAccent: onAccent)
                }
            }
        }
    }
}

@available(iOS 17.0, *)
struct PoraActionButton<Action: AppIntent>: View {
    let intent: Action
    let label: String
    let accent: Color
    let onAccent: Color

    var body: some View {
        Button(intent: intent) {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(onAccent)
                .lineLimit(1)
                .fixedSize()
        }
        .tint(accent)
        .buttonStyle(.borderedProminent)
    }
}

@available(iOS 16.1, *)
private struct TripCounter: View {
    let state: ShoppingTripAttributes.ContentState

    var body: some View {
        Text("\(state.done)/\(state.total)").monospacedDigit()
    }
}

@available(iOS 16.1, *)
private struct TripProgress: View {
    let state: ShoppingTripAttributes.ContentState
    let accent: Color

    var body: some View {
        ProgressView(value: Double(state.done), total: Double(max(state.total, 1)))
            .tint(accent)
            .accessibilityHidden(true)
    }
}
