import SwiftUI

/// An SF Symbol centered in a fixed square box, so glyphs of different
/// shapes (a wide envelope, a tall `apple.logo`, a star) take the same space
/// and the text beside them lines up.
///
/// - `size`: the box, which is what the layout sees.
/// - `offsetY`: optical centering for glyphs whose drawing sits off-center.
/// - `touchTarget`: the tappable square, centered on the box. Larger than
///   `size` grows the hit area (e.g. 44 for the HIG minimum) without moving
///   anything; nil keeps it equal to the box.
struct IconBox: View {
    let systemName: String
    var size: CGFloat = 22
    var font: Font = .body
    var offsetY: CGFloat = 0
    var touchTarget: CGFloat? = nil

    var body: some View {
        Image(systemName: systemName)
            .font(font)
            .offset(y: offsetY)
            .frame(width: size, height: size)
            .tapZone(growBy: max(0, ((touchTarget ?? size) - size) / 2))
    }
}

extension View {
    func tapZone(growBy grow: CGFloat) -> some View {
        contentShape(Rectangle().inset(by: -grow))
    }
}
