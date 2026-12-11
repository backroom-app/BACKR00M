import Foundation

enum PictureFit: Hashable, Sendable {
    case alone
    case inBox(inset: CGFloat)
    case inCard(corner: CGFloat, inset: CGFloat)
    case cell
    case person
    case nested(corner: CGFloat)
}

struct PictureNest: Equatable, Sendable {
    let picture: CGFloat
    let padding: CGFloat
    var container: CGFloat { picture + padding }
}

enum Picture {
    static func corner(_ side: CGFloat, _ fit: PictureFit = .alone) -> CGFloat {
        let own = side * Design.Shared.pictureCornerShare
        switch fit {
        case .alone:
            return own
        case .inBox(let inset):
            return min(side * Design.Shared.pictureCornerCap, max(own, Design.List.boxCorner - inset))
        case .inCard(let card, let inset):
            return min(side * Design.Shared.pictureCornerCap, max(own, card - inset))
        case .cell:
            return 0
        case .person:
            return side * Design.Shared.pictureCornerCap
        case .nested(let corner):
            return min(side * Design.Shared.pictureCornerCap, max(0, corner))
        }
    }

    static func ring(around side: CGFloat, padding: CGFloat, _ fit: PictureFit = .alone) -> CGFloat {
        corner(side, fit) + padding
    }

    static func nest(_ side: CGFloat, _ fit: PictureFit, padding: CGFloat, container: CGFloat) -> PictureNest {
        let cap = side * Design.Shared.pictureCornerCap
        let picture = fit == .person ? cap : min(cap, max(0, container - padding))
        return PictureNest(picture: picture, padding: padding)
    }

    static func boxPadding(_ side: CGFloat, _ fit: PictureFit) -> CGFloat {
        max(0, Design.List.boxCorner - corner(side, fit))
    }
}
