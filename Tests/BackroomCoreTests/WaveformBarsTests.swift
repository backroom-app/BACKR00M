import Foundation
import Testing
@testable import BackroomCore

struct WaveformBarsTests {
    let bars: [Float] = [0.2, 0.9, 0.5, 1, 0.05, 0.7]

    @Test func pressingMakesBarsTallerNeverWider() {
        let rest = WaveformBars.frames(bars, in: CGRect(x: 0, y: 0, width: 300, height: 9.5), restWidth: 300)
        let pressed = WaveformBars.frames(bars, in: CGRect(x: -10, y: 0, width: 320, height: 17), restWidth: 300)
        #expect(rest.count == pressed.count)
        for (a, b) in zip(rest, pressed) {
            #expect(abs(a.width - b.width) < 0.0001, "pressing the waveform makes its bars taller, never wider (owner, Dec 12)")
            #expect(b.height > a.height, "pressing the waveform makes its bars taller")
        }
    }

    @Test func barsReachBothEndsOfTheTrack() {
        let rect = CGRect(x: 5, y: 0, width: 320, height: 17)
        let frames = WaveformBars.frames(bars, in: rect, restWidth: 300)
        #expect(abs((frames.first?.minX ?? 0) - rect.minX) < 0.0001, "the first bar starts where the track starts")
        #expect(abs((frames.last?.maxX ?? 0) - rect.maxX) < 0.0001, "the last bar ends where the track ends, so the played part lines up with the time")
    }

    @Test func barWidthComesFromTheRestWidthAndTheGap() {
        let frames = WaveformBars.frames(bars, in: CGRect(x: 0, y: 0, width: 400, height: 10), restWidth: 300)
        let gaps = CGFloat(bars.count - 1) * Design.NowPlaying.waveBarGap
        #expect(abs((frames.first?.width ?? 0) - (300 - gaps) / CGFloat(bars.count)) < 0.0001, "each bar is the rest width shared out after the gaps")
    }

    @Test func aNarrowerFrameNarrowsTheBars() {
        let wide = WaveformBars.frames(bars, in: CGRect(x: 0, y: 0, width: 300, height: 10), restWidth: 300)
        let narrow = WaveformBars.frames(bars, in: CGRect(x: 0, y: 0, width: 150, height: 10), restWidth: 300)
        #expect((narrow.first?.width ?? 0) < (wide.first?.width ?? 0), "a frame narrower than the rest width (mid-animation) draws thinner bars that still fit")
        #expect((narrow.last?.maxX ?? 0) <= 150.0001)
    }

    @Test func quietBarsKeepAFloorAndLoudOnesStopAtTheTop() {
        let frames = WaveformBars.frames([0, 2], in: CGRect(x: 0, y: 0, width: 100, height: 40), restWidth: 100)
        #expect(abs(frames[0].height - 40 * CGFloat(WaveformBars.quietest)) < 0.0001, "a silent moment still shows a short bar")
        #expect(abs(frames[1].height - 40) < 0.0001, "a level over 1 fills the height and no more")
        #expect(abs(frames[0].midY - 20) < 0.0001, "bars are centered on the track")
    }

    @Test func tinyFramesKeepVisibleBars() {
        let frames = WaveformBars.frames(Array(repeating: 0.5, count: 200), in: CGRect(x: 0, y: 0, width: 100, height: 2), restWidth: 100)
        #expect(frames.allSatisfy { $0.width >= Design.NowPlaying.waveBarMinWidth && $0.height >= Design.NowPlaying.waveBarMinHeight }, "bars never shrink below a visible size")
    }

    @Test func oneBarAndNoBars() {
        #expect(WaveformBars.frames([], in: CGRect(x: 0, y: 0, width: 100, height: 10), restWidth: 100).isEmpty)
        let one = WaveformBars.frames([1], in: CGRect(x: 3, y: 0, width: 100, height: 10), restWidth: 100)
        #expect(one.count == 1 && abs(one[0].minX - 3) < 0.0001, "a single bar sits at the start")
    }

    @Test func twoBarsReachBothEndsOfTheTrack() {
        let rect = CGRect(x: 5, y: 0, width: 100, height: 10)
        let two = WaveformBars.frames([0.5, 0.5], in: rect, restWidth: 100)
        #expect(two.count == 2)
        #expect(abs((two.first?.minX ?? 0) - rect.minX) < 0.0001, "the first of two bars starts where the track starts")
        #expect(abs((two.last?.maxX ?? 0) - rect.maxX) < 0.0001, "the second of two bars ends where the track ends, not on top of the first (review2-6)")
    }
}
