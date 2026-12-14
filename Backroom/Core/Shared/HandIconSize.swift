import Foundation

enum HandIconSize {
    static let plainFrom: CGFloat = min(Design.NowPlaying.transportSkipFont, Design.NowPlaying.transportPlayFont, Design.NowPlaying.transportPauseFont)

    static func drawsHand(at size: CGFloat) -> Bool {
        size < plainFrom
    }
}
