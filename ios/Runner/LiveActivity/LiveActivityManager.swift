import ActivityKit
import Flutter
import Foundation

/// Канал `pora/live_activity` из Dart (`LiveActivityBridge`): важные
/// напоминания и поход в магазин на экране блокировки и в Dynamic Island.
final class LiveActivityManager {
    static let shared = LiveActivityManager()

    /// Обновления похода идут строго по очереди: `Task` порядка не обещает.
    private var tripWork: Task<Void, Never>?

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: "pora/live_activity", binaryMessenger: messenger)
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        // Без Live Activities Dart показывает обычное уведомление.
        guard #available(iOS 16.2, *) else {
            result(false)
            return
        }
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "start":
            result(startReminder(args))
        case "end":
            guard let itemId = args["itemId"] as? String else { return result(nil) }
            Task { await endReminder(itemId: itemId) }
            result(nil)
        case "showTrip":
            guard let trip = Trip(args) else { return result(false) }
            enqueue(result) { await self.showTrip(trip, start: args["start"] as? Bool ?? false) }
        case "endTrip":
            enqueue(result) { await self.endTrips(keepingFinale: true) }
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Важное напоминание

    @available(iOS 16.2, *)
    private func startReminder(_ args: [String: Any]) -> Bool {
        guard let itemId = args["itemId"] as? String,
              let title = args["title"] as? String,
              let art = args["art"] as? String,
              let tint = args["tint"] as? Int,
              // Пользователь мог запретить Live Activities в настройках.
              ActivityAuthorizationInfo().areActivitiesEnabled
        else { return false }
        // Для этого товара активность уже идёт — не плодим новую.
        if Activity<PoraActivityAttributes>.activities.contains(where: {
            $0.attributes.itemId == itemId
        }) { return true }

        let attributes = PoraActivityAttributes(
            itemId: itemId,
            title: title,
            subtitle: args["subtitle"] as? String ?? "",
            actionLabel: args["actionLabel"] as? String ?? "",
            face: ProductFace(art: art, tint: tint))
        return request(attributes, state: .init(bought: false))
    }

    @available(iOS 16.2, *)
    private func endReminder(itemId: String) async {
        for activity in Activity<PoraActivityAttributes>.activities
        where activity.attributes.itemId == itemId {
            if await ActivityFinale.isPlaying(activity.id) { continue }
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    // MARK: - Поход в магазин

    /// Аргументы `showTrip` — `ShoppingTrip.toJson()`.
    @available(iOS 16.2, *)
    private struct Trip {
        let attributes: ShoppingTripAttributes
        let state: ShoppingTripAttributes.ContentState

        init?(_ args: [String: Any]) {
            var json = args
            json["start"] = nil
            guard let data = try? JSONSerialization.data(withJSONObject: json),
                  let attributes = try? JSONDecoder().decode(
                    ShoppingTripAttributes.self, from: data),
                  let state = try? JSONDecoder().decode(
                    ShoppingTripAttributes.ContentState.self, from: data)
            else { return nil }
            self.attributes = attributes
            self.state = state
        }
    }

    @available(iOS 16.2, *)
    @MainActor
    private func showTrip(_ trip: Trip, start: Bool) async {
        if start {
            await endTrips(keepingFinale: false)
            TakenItems.current = TakenItems()
            guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
            _ = request(trip.attributes, state: trip.state)
            return
        }
        // Смахнули — `activities` пуст, заново не поднимаем.
        let fresh = TakenItems.current.removed(from: trip.state)
        for activity in Activity<ShoppingTripAttributes>.activities {
            let state = fresh.following(activity.content.state)
            await activity.update(ActivityContent(state: state, staleDate: nil))
        }
    }

    @available(iOS 16.2, *)
    private func endTrips(keepingFinale: Bool) async {
        for activity in Activity<ShoppingTripAttributes>.activities {
            if keepingFinale, await ActivityFinale.isPlaying(activity.id) { continue }
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    private func enqueue(
        _ result: @escaping FlutterResult, _ work: @escaping () async -> Void
    ) {
        let previous = tripWork
        tripWork = Task { @MainActor in
            await previous?.value
            await work()
            result(nil)
        }
    }

    @available(iOS 16.2, *)
    private func request<A: ActivityAttributes>(_ attributes: A, state: A.ContentState) -> Bool {
        do {
            _ = try Activity.request(
                attributes: attributes,
                content: ActivityContent(state: state, staleDate: nil))
            return true
        } catch {
            NSLog("LiveActivity start error: \(error.localizedDescription)")
            return false
        }
    }
}
