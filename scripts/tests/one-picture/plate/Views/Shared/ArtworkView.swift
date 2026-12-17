import SwiftUI

extension View {
    func picture(width: CGFloat, height: CGFloat, _ fit: PictureFit = .alone) -> some View {
        let side = max(width, height)
        return frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous))
            .background { PictureShadow(side: side, fit: fit) }
    }
}

struct PictureShadow: View {
    let side: CGFloat
    let fit: PictureFit

    var body: some View {
        if side >= Design.Shared.pictureShadowFrom {
            RoundedRectangle(cornerRadius: Picture.corner(side, fit), style: .continuous)
                .fill(.black)
                .shadow(color: .black.opacity(Design.Shared.pictureShadowOpacity),
                        radius: Design.Shared.pictureShadowRadius, y: Design.Shared.pictureShadowY)
                .allowsHitTesting(false)
        }
    }
}
