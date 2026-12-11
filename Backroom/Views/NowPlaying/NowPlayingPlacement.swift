import Foundation

enum NowPlayingPlacement {
    static let paneGap: CGFloat = Design.Space.m

    static func paneBottom(barRowTop: CGFloat) -> CGFloat {
        barRowTop + Design.NowPlaying.progressBarTop - paneGap
    }
}
