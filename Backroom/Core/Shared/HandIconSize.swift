import Foundation

enum HandIconSize {
    static let plainFrom: CGFloat = min(Design.NowPlaying.transportSkipFont, Design.NowPlaying.transportPlayFont, Design.NowPlaying.transportPauseFont)

    static let alwaysPlain: Set<String> = [
        "play.fill", "pause.fill", "forward.fill", "backward.fill", "play.circle", "play.circle.fill",
        "pause.circle", "pause.circle.fill", "forward.end.fill", "backward.end.fill", "play", "pause",
    ]

    static func drawsHand(at size: CGFloat) -> Bool {
        size < plainFrom
    }

    static func drawsHand(_ name: String, at size: CGFloat) -> Bool {
        !alwaysPlain.contains(name) && drawsHand(at: size)
    }

    static func drawsHand(_ name: String) -> Bool {
        !alwaysPlain.contains(name)
    }
}
