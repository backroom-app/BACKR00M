import Foundation

enum PictureFit: Hashable, Sendable {
    case alone
    case inBox(inset: CGFloat)
    case inCard(corner: CGFloat, inset: CGFloat)
    case cell
    case person
    case topBar
    case card
}

struct PictureNest: Equatable, Sendable {
    let picture: CGFloat
    let padding: CGFloat
    let container: CGFloat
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
        case .topBar:
            return side / 2
        case .card:
            return card(side).picture
        }
    }

    static func rim(_ side: CGFloat, base: CGFloat) -> CGFloat {
        guard side >= Design.Shared.pictureGlassRimFrom else { return 0 }
        return min(base, side / Design.Shared.pictureGlassRimSidePerPoint)
    }

    static func ring(around side: CGFloat, padding: CGFloat, _ fit: PictureFit = .alone) -> CGFloat {
        corner(side, fit) + padding
    }

    static func card(_ side: CGFloat) -> PictureNest {
        let pad = padding(side)
        let box = boxCorner(height: side + 2 * pad)
        let picture = corner(side, .inCard(corner: box, inset: pad))
        return PictureNest(picture: picture, padding: pad, container: min(box, picture + pad))
    }

    static func boxCorner(height: CGFloat) -> CGFloat {
        min(Design.List.boxCorner, max(0, height) / 2)
    }

    static func padding(_ side: CGFloat) -> CGFloat {
        Design.Shared.picturePadding * (max(0, side) / Design.Shared.picturePaddingSide).squareRoot()
    }

    static func columnPadding(_ width: CGFloat) -> CGFloat {
        let square = Design.Shared.picturePadding * Design.Shared.picturePadding / Design.Shared.picturePaddingSide
        return (square * square + square * max(0, width)).squareRoot() - square
    }
}
