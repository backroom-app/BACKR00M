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
        if Picture.rim(side, base: Design.Shared.pictureGlassRim) > 0 {
            DockGlass(corner: corner)
                .overlay { RoundedRectangle(cornerRadius: corner, style: .continuous).strokeBorder(.white.opacity(0.4), lineWidth: 1) }
                .allowsHitTesting(false)
        }
    }
}
