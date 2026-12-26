import SwiftUI

/// Палитра приложения: PoraColors / PoraColorsDark.
enum PoraPalette {
    static let background = adaptive(light: 0xFFFFFF, dark: 0x131313)
    static let accent = adaptive(light: 0xD43D1F, dark: 0xFF7A5C)
    static let ink = adaptive(light: 0x191919, dark: 0xF2F2F2)
    static let muted = adaptive(light: 0x5E5E5E, dark: 0xB8B8B8)
    static let onAccent = adaptive(light: 0xFFFFFF, dark: 0x191919)

    /// Live Activity тёмная в любой теме: островок чёрный всегда, а экран блокировки
    /// берёт фон и содержимое из разных схем, и адаптивный текст сливается с фоном.
    static let activityBackground = Color(uiColor: UIColor(rgb: 0x131313))
    static let activityAccent = Color(uiColor: UIColor(rgb: 0xFF7A5C))
    static let activityInk = Color(uiColor: UIColor(rgb: 0xF2F2F2))
    static let activityMuted = Color(uiColor: UIColor(rgb: 0xB8B8B8))
    static let activityOnAccent = Color(uiColor: UIColor(rgb: 0x191919))
    /// Незаполненная часть прогресса — `border` тёмной темы.
    static let activityTrack = Color(uiColor: UIColor(rgb: 0x3A3A3A))

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

extension Color {
    init(argb: Int) { self.init(uiColor: UIColor(rgb: UInt32(argb & 0xFFFFFF))) }
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1)
    }
}

enum PoraLink {
    /// `homeWidget` — метка, по которой плагин home_widget узнаёт свои ссылки.
    static func list(_ listId: String?) -> URL {
        var parts = URLComponents()
        parts.scheme = "pora"
        parts.host = "widget"
        parts.queryItems = [URLQueryItem(name: "homeWidget", value: nil)]
        if let listId { parts.queryItems?.append(URLQueryItem(name: "list-id", value: listId)) }
        return parts.url!
    }
}
