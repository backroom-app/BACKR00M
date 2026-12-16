import SwiftUI

struct PictureEdge: View {
    let side: CGFloat
    var fit: PictureFit = .alone

    var body: some View {
        Color.clear
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit)))
            .allowsHitTesting(false)
    }
}
