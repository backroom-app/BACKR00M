import Foundation
import Testing
@testable import BackroomCore

struct EqualizerGateTests {
    private var shaped: EQState {
        var state = EQState()
        state.choose("builtin.bass")
        state.on = true
        return state
    }

    @Test func lockedEditsAskForThePlansAndChangeNothing() {
        let state = shaped
        #expect(EQGate.changed(state, unlocked: false) { $0.on = false } == nil, "a locked edit is refused so the plans sheet opens")
        #expect(EQGate.asks(unlocked: false), "a locked tap on the equalizer shows the plans")
        #expect(!EQGate.asks(unlocked: true), "unlocked just edits")
        let next = EQGate.changed(state, unlocked: true) { $0.settings.preamp = -4 }
        #expect(next?.settings.preamp == -4 && next?.on == true, "an unlocked edit lands")
    }

    @Test func aLapsedPlanBypassesAndKeepsTheSettings() {
        let state = shaped
        #expect(EQGate.plays(state, unlocked: true))
        #expect(!EQGate.plays(state, unlocked: false), "a lapsed plan plays every song flat")
        #expect(state.on && state.presetID == "builtin.bass", "and keeps the user's equalizer as it was")
        var off = state
        off.on = false
        #expect(!EQGate.plays(off, unlocked: true), "an equalizer switched off plays flat")
    }

    @Test func debugBuildsStayUnlocked() {
        #expect(EQGate.unlocked(debug: true) { false }, "Debug builds edit and play the equalizer without a plan")
        #expect(!EQGate.unlocked(debug: false) { false })
        #expect(EQGate.unlocked(debug: false) { true })
        #expect(UnlockFeature.allCases.contains(.equalizer))
    }

    @Test func theFrequencySliderIsTheCurveDotsLogScale() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 3)
        #expect(EQSlider.position(band, .frequency) == EQCurveScale.x(1000), "the slider and the curve's dot move together")
        let middle = EQSlider.moved(band, .frequency, to: 0.5).frequency
        #expect(abs(middle - 632.5) < 0.1, "the middle of the slider is the middle of 20 Hz to 20 kHz on a log scale, \(middle)")
        #expect(EQSlider.moved(band, .frequency, to: 0).frequency == 20 && EQSlider.moved(band, .frequency, to: 1).frequency == 20_000)
        let back = EQSlider.moved(band, .frequency, to: EQSlider.position(band, .frequency)).frequency
        #expect(abs(back - 1000) < 0.1, "putting the slider where it reads keeps the frequency")
    }

    @Test func theGainSliderIsLinearInTenthsOfADecibel() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 0)
        #expect(EQSlider.position(band, .gain) == 0.5)
        #expect(EQSlider.moved(band, .gain, to: 1).gain == EQLimits.mostGain && EQSlider.moved(band, .gain, to: 0).gain == -EQLimits.mostGain)
        #expect(EQSlider.moved(band, .gain, to: 0.5731).gain == 3.5, "gain moves in 0.1 dB steps")
        let pass = EQBand(kind: .lowPass, frequency: 1000, gain: 0)
        #expect(EQSlider.moved(pass, .gain, to: 1) == pass, "a filter with no gain ignores the gain slider")
    }

    @Test func theQSliderIsALogScale() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 3, q: 1)
        let middle = EQSlider.moved(band, .q, to: 0.5).q
        #expect(middle == 1.55, "the middle of Q 0.1 to 24 is their geometric mean, \(middle)")
        #expect(EQSlider.moved(band, .q, to: 0).q == EQLimits.lowestQ && EQSlider.moved(band, .q, to: 1).q == EQLimits.highestQ)
        #expect(abs(EQSlider.moved(band, .q, to: EQSlider.position(band, .q)).q - 1) < 0.01)
    }

    @Test func aTypedValueIsReadAndKeptInRange() {
        let band = EQBand(kind: .peak, frequency: 1000, gain: 0, q: 1)
        #expect(EQSlider.typed(band, .frequency, "2.5k")?.frequency == 2500)
        #expect(EQSlider.typed(band, .frequency, "1,2 kHz")?.frequency == 1200)
        #expect(EQSlider.typed(band, .frequency, "250 Hz")?.frequency == 250)
        #expect(EQSlider.typed(band, .frequency, "99999")?.frequency == EQLimits.highestFrequency, "a typed value is clamped")
        #expect(EQSlider.typed(band, .gain, "+3.5 dB")?.gain == 3.5)
        #expect(EQSlider.typed(band, .q, "Q 2")?.q == 2)
        #expect(EQSlider.typed(band, .gain, "loud") == nil, "words that are no number change nothing")
        #expect(EQSlider.typed(EQBand(kind: .notch, frequency: 1000), .gain, "3") == nil)
    }
}
