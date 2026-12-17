#if canImport(CoreGraphics)
import CoreGraphics
#endif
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
        let target = headerSlot.flatMap { $0.isEmpty ? nil : CGPoint(x: $0.midX, y: $0.midY) } ?? queueArtCenter
        return CGSize(width: target.x - artRest.midX, height: target.y - artRest.midY)
    }
}
