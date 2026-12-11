import Foundation

enum PictureFit: Hashable, Sendable {
    case alone
    case inBox(inset: CGFloat)
    case inCard(corner: CGFloat, inset: CGFloat)
    case cell
    case person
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
            return side * Design.Shared.personCornerShare
        }
    }

    static func ring(around side: CGFloat, padding: CGFloat, _ fit: PictureFit = .alone) -> CGFloat {
        corner(side, fit) + padding
    }
}
