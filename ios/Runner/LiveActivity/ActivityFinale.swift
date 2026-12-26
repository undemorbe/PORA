import Foundation

/// Последний кадр Live Activity («Всё куплено»). Пока он на экране, завершение
/// из Dart активность не убирает: кнопка снимет её сама.
@MainActor
enum ActivityFinale {
    private static var playing: Set<String> = []

    static func isPlaying(_ activityId: String) -> Bool { playing.contains(activityId) }

    /// Вызывать до `PendingBought.add`: узнав о товаре, Dart сразу завершает активность.
    static func begin(_ activityId: String) { playing.insert(activityId) }

    /// Даёт рассмотреть кадр.
    static func hold(_ activityId: String) async {
        try? await Task.sleep(nanoseconds: 3_000_000_000)
        playing.remove(activityId)
    }
}
