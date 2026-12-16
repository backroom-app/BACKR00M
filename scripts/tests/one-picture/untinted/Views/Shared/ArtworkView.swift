import SwiftUI

extension View {
    func picture(width: CGFloat, height: CGFloat, _ fit: PictureFit = .alone) -> some View {
        let side = max(width, height)
        return frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
            .overlay { GlassRim(corner: Picture.corner(side, fit), side: min(width, height)) }
    }
}

struct GlassRim: View {
    let corner: CGFloat
    var side: CGFloat = .infinity

    var body: some View {
        stock
    }

    @ViewBuilder var stock: some View {
        let width = Picture.rim(side, base: Design.Shared.pictureGlassRim)
        if width > 0 {
            Color.clear
                .glassEffect(.clear, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
                .mask { GlassRimRing(corner: corner, width: width).fill(style: FillStyle(eoFill: true)) }
                .allowsHitTesting(false)
        }
    }
}
