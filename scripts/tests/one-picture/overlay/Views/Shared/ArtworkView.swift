import SwiftUI

struct PictureEdge: ViewModifier {
    let side: CGFloat
    var fit: PictureFit = .alone

    @ViewBuilder
    func body(content: Content) -> some View {
        if fit == .cell {
            content
        } else {
            content.glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
                .overlay { Rectangle().glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous)) }
        }
    }
}
