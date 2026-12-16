import Foundation

enum NowPlayingPlacement {
    static let paneGap: CGFloat = Design.Space.m

    static func paneBottom(barRowTop: CGFloat) -> CGFloat {
        barRowTop + Design.NowPlaying.progressBarTop - paneGap
    }

    static let queueArtCenter = CGPoint(x: Design.NowPlaying.queueHeaderSide + Design.NowPlaying.queueHeaderArt / 2,
                                        y: Design.NowPlaying.queueHeaderTop + Design.NowPlaying.queueHeaderArt / 2)

    static func queueArtShift(artRest: CGRect, headerSlot: CGRect? = nil) -> CGSize {
        guard !artRest.isEmpty else { return .zero }
        return CGSize(width: queueArtCenter.x - artRest.midX, height: queueArtCenter.y - artRest.midY)
    }
}
