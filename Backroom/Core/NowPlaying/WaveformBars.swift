#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

enum WaveformBars {
    static let quietest: Float = 0.16

    static func frames(_ bars: [Float], in rect: CGRect, restWidth: CGFloat) -> [CGRect] {
        guard !bars.isEmpty else { return [] }
        let count = CGFloat(bars.count)
        let gap = Design.NowPlaying.waveBarGap
        let width = max(Design.NowPlaying.waveBarMinWidth, (min(restWidth, rect.width) - (count - 1) * gap) / count)
        let step = bars.count > 1 ? (rect.width - width) / (count - 1) : 0
        return bars.enumerated().map { index, level in
            let height = max(Design.NowPlaying.waveBarMinHeight, rect.height * CGFloat(min(max(level, quietest), 1)))
            return CGRect(x: rect.minX + CGFloat(index) * step, y: rect.midY - height / 2, width: width, height: height)
        }
    }
}
