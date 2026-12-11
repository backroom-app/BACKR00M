import SwiftUI

struct PictureEdge: View {
    let side: CGFloat
    var fit: PictureFit = .alone

    var body: some View {
        RoundedRectangle(cornerRadius: Picture.corner(side, fit))
            .strokeBorder(LinearGradient(colors: [.white.opacity(0.4), .white.opacity(0.08), .white.opacity(0.22)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing),
                          lineWidth: Design.Shared.pictureEdge)
            .blendMode(.plusLighter)
            .allowsHitTesting(false)
    }
}
