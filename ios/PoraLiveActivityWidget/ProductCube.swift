import SwiftUI

/// Грань куба: товар или, без него, галочка «всё куплено».
@available(iOS 16.1, *)
struct CubeSide: Identifiable {
    static let finishedId = "finished"

    let id: String
    let face: ProductFace?
    /// 0 — грань на виду, -1 — уже ушла вверх, 1 — ждёт снизу.
    let turn: Int
}

/// Плитка товара как грань куба: сменился товар — куб перекатывается на
/// следующую. Грани живут в дереве постоянно, меняется только угол: свои
/// переходы (`transition`) система в Live Activity заменяет растворением.
@available(iOS 16.1, *)
struct ProductCube: View {
    let sides: [CubeSide]
    let size: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let perspective: CGFloat = 0.5
    /// `anchorZ` приближает грань к зрителю, и она рисуется в
    /// 1 / (1 - perspective / 2) раза крупнее. Только ровно при 0° SwiftUI
    /// этого не делает — размер куба скакал бы, поэтому в покое угол чуть
    /// больше нуля, а масштаб возвращает кубу его размер.
    private static let restAngle = 0.01
    /// Насколько ушедшая грань опускается за новую, в долях размера.
    private static let tuck: CGFloat = 0.14
    private var scale: CGFloat { reduceMotion ? 1 : 1 - Self.perspective / 2 }

    var body: some View {
        ZStack {
            ForEach(sides) { side in
                CubeFace(face: side.face, size: size)
                    .rotation3DEffect(
                        .degrees(angle(of: side)),
                        axis: (x: 1, y: 0, z: 0),
                        // Вокруг центра куба, а не самой грани.
                        anchor: .center, anchorZ: -size / 2,
                        perspective: Self.perspective)
                    // Иначе ушедшая грань выглядывает из-за скруглённых углов.
                    .offset(y: side.turn < 0 ? size * Self.tuck : 0)
                    // Ушедшая грань остаётся сплошной: её закрывает новая.
                    .opacity(side.turn > 0 ? 0 : 1)
                    .zIndex(side.turn == 0 ? 1 : 0)
            }
        }
        .scaleEffect(scale)
        .frame(width: size, height: size)
        .animation(ActivityMotion.roll, value: sides.first { $0.turn == 0 }?.id)
        .accessibilityHidden(true)
    }

    private func angle(of side: CubeSide) -> Double {
        reduceMotion ? 0 : Double(side.turn) * -90 + Self.restAngle
    }
}

enum ActivityMotion {
    static let roll = Animation.spring(response: 0.7, dampingFraction: 0.72)
    static let fill = Animation.spring(response: 0.5, dampingFraction: 0.8)
}

@available(iOS 16.1, *)
private struct CubeFace: View {
    let face: ProductFace?
    let size: CGFloat

    /// Толщина плитки: сплошная боковая грань вместо тени.
    private var depth: CGFloat { size * 0.07 }

    var body: some View {
        let tint = face.map { Color(argb: $0.tint) } ?? PoraPalette.activityAccent
        let shape = RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
        ZStack(alignment: .top) {
            shape.fill(tint)
                .overlay(shape.fill(Color.black.opacity(0.32)))
                .frame(height: size - depth)
                .offset(y: depth)
            shape.fill(tint).frame(height: size - depth)
                .overlay(picture)
        }
        .frame(width: size, height: size, alignment: .top)
    }

    @ViewBuilder private var picture: some View {
        if let face {
            Image("product_\(face.art)")
                .resizable()
                .scaledToFit()
                .padding(size * 0.08)
        } else {
            Image(systemName: "checkmark")
                .font(.system(size: size * 0.44, weight: .bold))
                .foregroundColor(PoraPalette.activityOnAccent)
        }
    }
}
