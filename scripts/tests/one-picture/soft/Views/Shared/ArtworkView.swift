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
        let width = Picture.rim(side, base: Design.Shared.pictureGlassRim)
        if width > 0 {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .strokeBorder(.white.opacity(Design.Shared.pictureGlassRimWhite), lineWidth: width)
                .blur(radius: width / 2)
                .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
                .allowsHitTesting(false)
        }
    }
}
