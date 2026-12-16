import Foundation
import Testing
@testable import BackroomCore

struct EqualizerCurveScaleTests {
    @Test func theCurveIsLogarithmicFromTwentyToTwentyThousand() {
        #expect(EQCurveScale.x(20) == 0 && EQCurveScale.x(20000) == 1)
        #expect(abs(EQCurveScale.x(632.4555) - 0.5) < 1e-6, "the middle of the curve is not 632 Hz")
        #expect(abs(EQCurveScale.frequency(x: EQCurveScale.x(1234)) - 1234) < 1e-6)
    }

    @Test func gainIsUpAndMatchesItsMark() {
        #expect(EQCurveScale.y(EQCurveScale.shownGain) == 0 && EQCurveScale.y(-EQCurveScale.shownGain) == 1 && EQCurveScale.y(0) == 0.5)
        #expect(abs(EQCurveScale.gain(y: EQCurveScale.y(-7.5)) + 7.5) < 1e-9)
    }

    @Test func draggingMovesGainOnlyWhereABandHasGain() {
        let peak = EQCurveScale.dragged(EQBand(kind: .peak, frequency: 100), toX: 0.5, y: 0.25)
        #expect(abs(peak.frequency - 632.5) < 0.06 && peak.gain == 9, "dragged peak: \(peak)")
        let pass = EQCurveScale.dragged(EQBand(kind: .highPass, frequency: 100), toX: 0.5, y: 0)
        #expect(pass.gain == 0, "a high pass took a gain from the drag")
    }

    @Test func pinchingOutWidensTheBand() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 3, q: 2)
        #expect(EQCurveScale.pinched(band, by: 2).q == 1, "pinching out did not widen (lower Q)")
        #expect(EQCurveScale.pinched(band, by: 0).q == 2)
    }

    @Test func aNewBandGoesInTheWidestGap() {
        #expect(EQCurveScale.newBandFrequency(among: []) == 632)
        let low = EQCurveScale.newBandFrequency(among: [EQBand(frequency: 1000), EQBand(frequency: 5000)])
        #expect(low < 1000, "a new band lands at \(low) Hz, not in the wide gap below 1 kHz")
        let apart = EQCurveScale.newBandFrequency(among: [EQBand(frequency: 632)])
        #expect(abs(EQCurveScale.x(apart) - 0.5) > 0.2, "a new band lands on top of the one at 632 Hz: \(apart) Hz")
    }

    @Test func labelsReadLikeAnEqualizer() {
        #expect(EQText.frequency(105) == "105 Hz" && EQText.frequency(1000) == "1 kHz" && EQText.frequency(3352) == "3.4 kHz")
        #expect(EQText.shortFrequency(16000) == "16k" && EQText.shortFrequency(62) == "62")
        #expect(EQText.gain(3) == "+3.0 dB" && EQText.gain(-0.04) == "0.0 dB" && EQText.gain(-2.26) == "-2.3 dB")
        let clipping = EQHeadroom(EQSettings(bands: [EQBand(frequency: 1000, gain: 6, q: 1)], autoHeadroom: false))
        #expect(EQText.headroom(clipping).hasPrefix("May clip by 6.0"), "\(EQText.headroom(clipping))")
        #expect(EQText.headroom(EQHeadroom(.flat)) == "Headroom 0.0 dB")
    }
}
