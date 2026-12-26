import Foundation

/// Картинка и цвет плитки товара — как в приложении (`ProductCatalog`).
struct ProductFace: Codable, Hashable {
    /// Имя картинки из `assets/products3d/`; уменьшенные копии — в `ProductArt.xcassets`.
    let art: String
    /// ARGB фона плитки.
    let tint: Int
}
