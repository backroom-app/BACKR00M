import SwiftUI

struct PictureEdge: View {
    let side: CGFloat
    var fit: PictureFit = .alone

    var body: some View {
        let corner = Picture.corner(side, fit)
        Color.clear
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: corner))
            .mask { PictureRim(corner: corner, width: Design.Shared.pictureGlassRim).fill(style: FillStyle(eoFill: true)) }
            .allowsHitTesting(false)
    }
}
