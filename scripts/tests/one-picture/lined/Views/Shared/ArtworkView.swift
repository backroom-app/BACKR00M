import SwiftUI

extension View {
    func picture(width: CGFloat, height: CGFloat, _ fit: PictureFit = .alone) -> some View {
        let side = max(width, height)
        return frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
            .overlay { PictureGlass(side: side, fit: fit) }
    }
}

struct PictureGlass: View {
    let side: CGFloat
    let fit: PictureFit

    var body: some View {
        RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous)
            .strokeBorder(.white.opacity(0.3), lineWidth: 1)
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
            .allowsHitTesting(false)
    }
}
