import Foundation

enum AlbumHeaderLayout: Equatable {
    case square
    case fullBleed

    static func choose(hasTallCover: Bool, animatedCoversOn: Bool, isPlaylist: Bool) -> AlbumHeaderLayout {
        hasTallCover && animatedCoversOn && !isPlaylist ? .fullBleed : .square
    }

    static func coverHeight(width: CGFloat, titleBlockHeight: CGFloat) -> CGFloat {
        width * 1.25 + titleBlockHeight
    }

    static func fadeStart(coverHeight: CGFloat) -> CGFloat {
        coverHeight * 0.55
    }
}
