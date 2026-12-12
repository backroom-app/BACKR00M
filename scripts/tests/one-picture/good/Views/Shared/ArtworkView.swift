import SwiftUI

struct PictureEdge: ViewModifier {
    let side: CGFloat
    var fit: PictureFit = .alone

    func body(content: Content) -> some View {
        content.glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
    }
}
