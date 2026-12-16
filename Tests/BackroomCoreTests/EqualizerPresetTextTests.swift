import Foundation
import Testing
@testable import BackroomCore

struct EqualizerPresetTextTests {
    private let autoEQ = """
    Preamp: -6.2 dB
    Filter 1: ON LSC Fc 105 Hz Gain 5.5 dB Q 0.70
    Filter 2: ON PK Fc 41 Hz Gain -1.4 dB Q 1.31
    Filter 3: ON PK Fc 3352 Hz Gain 4.1 dB Q 3.03
    Filter 4: OFF PK Fc 6000 Hz Gain -2.0 dB Q 2.00
    Filter 5: ON HSC Fc 10000 Hz Gain -2.6 dB Q 0.70
    """

    @Test func readsAnAutoEQProfile() throws {
        let read = try #require(EQPresetText.read(autoEQ), "an AutoEQ ParametricEQ.txt is not read")
        let s = read.settings
        #expect(s.mode == .parametric && s.preamp == -6.2)
        #expect(s.bands.count == 5)
        #expect(s.bands[0] == EQBand(kind: .lowShelf, frequency: 105, gain: 5.5, q: 0.70))
        #expect(s.bands[2] == EQBand(kind: .peak, frequency: 3352, gain: 4.1, q: 3.03))
        #expect(!s.bands[3].on, "an OFF filter is read as on")
        #expect(s.bands[4].kind == .highShelf)
        #expect(read.skipped == 0 && read.cut == 0)
    }

    @Test func writesWhatItReads() throws {
        let read = try #require(EQPresetText.read(autoEQ))
        let text = EQPresetText.written(read.settings)
        #expect(text.hasPrefix("Preamp: -6.2 dB\nFilter 1: ON LSC Fc 105 Hz Gain 5.5 dB Q 0.70\n"), "written: \(text)")
        #expect(text.contains("Filter 4: OFF PK Fc 6000 Hz Gain -2.0 dB Q 2.00"))
        #expect(EQPresetText.read(text)?.settings == read.settings, "a written profile does not read back the same")
    }

    @Test func readsEqualizerAPOSpellings() throws {
        let text = """
        # my headphones
        Preamp: -3 dB
        Filter: ON PK Fc 200 Hz Gain 3 dB BW Oct 1
        Filter: ON LP Fc 18000 Hz
        Filter: ON NO Fc 60 Hz Q 30
        Filter 9: ON XX Fc 1 Hz
        Channel: L
        """
        let read = try #require(EQPresetText.read(text))
        #expect(read.settings.bands.map(\.kind) == [.peak, .lowPass, .notch])
        #expect(abs(read.settings.bands[0].q - 2.0.squareRoot()) < 1e-9, "BW Oct 1 is Q \(read.settings.bands[0].q)")
        #expect(read.settings.bands[1].q == EQLimits.defaultQ)
        #expect(read.skipped == 1, "an unknown filter type is not counted as skipped")
    }

    @Test func readsAGraphicEQLine() throws {
        let read = try #require(EQPresetText.read("GraphicEQ: 20 -4; 100 -2; 1000 0; 10000 3; 20000 5"))
        #expect(read.settings.mode == .graphic)
        let g = read.settings.graphicGains
        #expect(abs(g[5]) < 1e-9 && g[0] < -2 && g[9] > 3, "graphic gains \(g)")
    }

    @Test func keepsAtMostTheMostBands() throws {
        let lines = (1...20).map { "Filter \($0): ON PK Fc \($0 * 100) Hz Gain 1 dB Q 1" }.joined(separator: "\n")
        let read = try #require(EQPresetText.read(lines))
        #expect(read.settings.bands.count == EQLimits.mostBands && read.cut == 20 - EQLimits.mostBands)
    }

    @Test func refusesTextThatIsNotAProfile() {
        #expect(EQPresetText.read("hello\nworld") == nil)
        #expect(EQPresetText.read("") == nil)
    }

    @Test func clampsWildValues() throws {
        let read = try #require(EQPresetText.read("Filter 1: ON PK Fc 90000 Hz Gain 80 dB Q 0"))
        let band = read.settings.bands[0]
        #expect(band.frequency == EQLimits.highestFrequency && band.gain == EQLimits.mostGain && band.q == EQLimits.defaultQ)
    }

    @Test func outputsPickTheirPresetByDeviceThenName() {
        let pods = EQOutput(uid: "BT-1", name: "AirPods Pro")
        let rules = [EQOutputRule(output: pods, presetID: "user.pods"),
                     EQOutputRule(output: EQOutput(uid: "", name: "Car"), presetID: "user.car")]
        #expect(EQOutputPick.preset(for: pods, rules: rules, fallback: "x") == "user.pods")
        #expect(EQOutputPick.preset(for: EQOutput(uid: "BT-2", name: "airpods pro"), rules: rules, fallback: "x") == "user.pods", "another pair with the same name does not get its preset")
        #expect(EQOutputPick.preset(for: EQOutput(uid: "USB", name: "car"), rules: rules, fallback: "x") == "user.car")
        #expect(EQOutputPick.preset(for: EQOutput(uid: "Speaker", name: "Speaker"), rules: rules, fallback: "x") == "x")
        #expect(EQOutputPick.preset(for: nil, rules: rules, fallback: "x") == "x")
        let changed = EQOutputPick.setting(pods, to: nil, in: rules)
        #expect(changed.count == 1 && EQOutputPick.preset(for: pods, rules: changed, fallback: "x") == "x")
        let twin = EQOutput(uid: "BT-9", name: "AirPods Pro")
        let both = EQOutputPick.setting(twin, to: "user.twin", in: rules)
        #expect(EQOutputPick.setting(pods, to: nil, in: both).contains { $0.output == twin }, "removing one pair's preset removes another pair with the same name")
    }

    @Test func builtInPresetsHaveTheirOwnIDs() {
        #expect(Set(EQPresets.builtIn.map(\.id)).count == EQPresets.builtIn.count)
        #expect(EQPresets.builtIn.first?.settings == .flat)
    }
}
