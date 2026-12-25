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
            HStack(spacing: 12) {
                Image(systemName: "bell.fill")
                    .font(.title3).foregroundColor(PoraPalette.activityAccent)
                ReminderText(
                    reminder: context.attributes,
                    ink: PoraPalette.activityInk, muted: PoraPalette.activityMuted)
                Spacer(minLength: 0)
                ReminderButton(
                    reminder: context.attributes,
                    accent: PoraPalette.activityAccent, onAccent: PoraPalette.activityOnAccent)
            }
            .padding()
            .activityBackgroundTint(PoraPalette.activityBackground)
            .activitySystemActionForegroundColor(PoraPalette.activityInk)
            .widgetURL(PoraLink.list(nil))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "bell.fill")
                        .font(.title3)
                        .foregroundColor(PoraPalette.activityAccent)
                        .padding(.leading, 4)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack(spacing: 12) {
                        ReminderText(
                            reminder: context.attributes,
                            ink: PoraPalette.activityInk, muted: PoraPalette.activityMuted)
                        Spacer(minLength: 0)
                        ReminderButton(
                            reminder: context.attributes,
                            accent: PoraPalette.activityAccent, onAccent: PoraPalette.activityOnAccent)
                    }
                }
            } compactLeading: {
                Image(systemName: "bell.fill").foregroundColor(PoraPalette.activityAccent)
            } compactTrailing: {
                Text(context.attributes.title)
                    .lineLimit(1)
                    .frame(maxWidth: 72)
                    .foregroundColor(PoraPalette.activityAccent)
            } minimal: {
                Image(systemName: "bell.fill").foregroundColor(PoraPalette.activityAccent)
            }
            .widgetURL(PoraLink.list(nil))
            .keylineTint(PoraPalette.activityAccent)
        }
    }
}

@available(iOS 16.1, *)
private struct ReminderText: View {
    let reminder: PoraActivityAttributes
    let ink: Color
    let muted: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(reminder.title).font(.headline).foregroundColor(ink).lineLimit(2)
            if !reminder.subtitle.isEmpty {
                Text(reminder.subtitle).font(.subheadline).foregroundColor(muted).lineLimit(1)
            }
        }
    }
}

@available(iOS 16.1, *)
private struct ReminderButton: View {
    let reminder: PoraActivityAttributes
    let accent: Color
    let onAccent: Color

    var body: some View {
        if #available(iOS 17.0, *), !reminder.actionLabel.isEmpty {
            PoraActionButton(
                intent: MarkBoughtIntent(itemId: reminder.itemId), label: reminder.actionLabel,
                accent: accent, onAccent: onAccent)
        }
    }
}
