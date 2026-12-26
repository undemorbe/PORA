import ActivityKit
import AppIntents
import SwiftUI
import WidgetKit

@main
@available(iOS 16.1, *)
struct PoraWidgetBundle: WidgetBundle {
    var body: some Widget {
        ShoppingTripWidget()
        PoraLiveActivityWidget()
        PoraHomeWidget()
    }
}

/// Важное напоминание о товаре: экран блокировки и Dynamic Island.
@available(iOS 16.1, *)
struct PoraLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PoraActivityAttributes.self) { context in
            ReminderView(reminder: context.attributes, bought: context.state.bought, cube: 60)
                .padding(16)
                .activityBackgroundTint(PoraPalette.activityBackground)
                .activitySystemActionForegroundColor(PoraPalette.activityInk)
                .widgetURL(PoraLink.list(nil))
        } dynamicIsland: { context in
            let reminder = context.attributes
            let bought = context.state.bought
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "bell.fill")
                        .foregroundColor(PoraPalette.activityAccent)
                        .padding(.leading, 8)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ReminderView(reminder: reminder, bought: bought, cube: 52)
                        .padding(.horizontal, 8)
                        .padding(.bottom, 4)
                }
            } compactLeading: {
                ReminderCube(reminder: reminder, bought: bought, size: 24)
            } compactTrailing: {
                Image(systemName: "bell.fill").foregroundColor(PoraPalette.activityAccent)
            } minimal: {
                ReminderCube(reminder: reminder, bought: bought, size: 24)
            }
            .widgetURL(PoraLink.list(nil))
            .keylineTint(PoraPalette.activityAccent)
        }
    }
}

@available(iOS 16.1, *)
private struct ReminderView: View {
    let reminder: PoraActivityAttributes
    let bought: Bool
    let cube: CGFloat

    var body: some View {
        HStack(spacing: 12) {
            ReminderCube(reminder: reminder, bought: bought, size: cube)
            VStack(alignment: .leading, spacing: 2) {
                Text(bought ? reminder.actionLabel : reminder.title)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(PoraPalette.activityInk)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                if !reminder.subtitle.isEmpty {
                    Text(reminder.subtitle)
                        .font(.subheadline)
                        .foregroundColor(PoraPalette.activityMuted)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if #available(iOS 17.0, *), !bought, !reminder.actionLabel.isEmpty {
                PoraActionButton(
                    intent: MarkBoughtIntent(itemId: reminder.itemId), label: reminder.actionLabel)
            }
        }
    }
}

@available(iOS 16.1, *)
private struct ReminderCube: View {
    let reminder: PoraActivityAttributes
    let bought: Bool
    let size: CGFloat

    var body: some View {
        ProductCube(
            sides: [
                CubeSide(id: reminder.itemId, face: reminder.face, turn: bought ? -1 : 0),
                CubeSide(id: CubeSide.finishedId, face: nil, turn: bought ? 0 : 1),
            ],
            size: size)
    }
}
