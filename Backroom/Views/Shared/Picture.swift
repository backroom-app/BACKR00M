import Foundation

enum PictureFit: Hashable, Sendable {
    case alone
    case inBox(inset: CGFloat)
    case inCard(corner: CGFloat, inset: CGFloat)
    case cell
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
        }
    }

    static func ring(around side: CGFloat, padding: CGFloat) -> CGFloat {
        corner(side) + padding
    }
}
