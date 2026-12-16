import Foundation
import Testing
@testable import BackroomCore

struct EqualizerStateTests {
    private let pods = EQOutput(uid: "BT-1", name: "AirPods Pro")
    private let speaker = EQOutput(uid: "Speaker", name: "Speaker")

    @Test func choosingAPresetCopiesItsSettings() {
        var state = EQState()
        state.choose("builtin.bass")
        #expect(state.presetID == "builtin.bass" && state.settings == state.preset("builtin.bass")?.settings)
        #expect(state.presetName == "Bass Boost")
    }

    @Test func editingAPresetMakesItCustom() {
        var state = EQState()
        state.choose("builtin.bass")
        var changed = state.settings
        changed.preamp = -3
        state.edit(changed)
        #expect(state.presetID == nil && state.presetName == "Custom", "an edited preset still shows the preset's name")
        state.edit(changed)
        #expect(state.settings.preamp == -3)
    }

    @Test func savedPresetsCanBeRenamedAndDeleted() {
        var state = EQState()
        state.edit(EQSettings(bands: [EQBand(frequency: 300, gain: 2)]))
        #expect(state.saveAs("  Mine  ", id: "user.1")?.name == "Mine")
        #expect(state.saveAs("", id: "user.2") == nil && state.saveAs("Flat again", id: EQPresets.flatID) == nil, "a blank name or a built-in id makes a preset")
        state.rename("user.1", to: "Ours")
        #expect(state.userPresets.map(\.name) == ["Ours"])
        state.assign(pods, to: "user.1")
        state.delete("user.1")
        #expect(state.userPresets.isEmpty && state.outputRules.isEmpty, "deleting a preset leaves an output pointing at it")
        #expect(state.homePresetID == EQPresets.flatID)
        state.delete(EQPresets.flatID)
        #expect(state.preset(EQPresets.flatID) != nil)
    }

    @Test func plugingInHeadphonesPicksTheirPresetAndUnpluggingGoesBack() {
        var state = EQState()
        state.choose("builtin.vocal")
        state.assign(pods, to: "builtin.bass")
        state.moved(to: pods)
        #expect(state.presetID == "builtin.bass")
        state.moved(to: speaker)
        #expect(state.presetID == "builtin.vocal", "unplugging does not go back to the preset picked by hand")
    }

    @Test func anOutputWithNoPresetKeepsHandEdits() {
        var state = EQState()
        let custom = EQSettings(bands: [EQBand(frequency: 500, gain: -4)])
        state.edit(custom)
        state.moved(to: speaker)
        #expect(state.settings == custom, "moving to an output with no preset throws away hand edits")
    }

    @Test func notFollowingOutputsChangesNothing() {
        var state = EQState()
        state.followsOutput = false
        state.assign(pods, to: "builtin.bass")
        state.moved(to: pods)
        #expect(state.presetID == EQPresets.flatID)
    }

    @Test func anOldOrPartFileStillLoads() throws {
        let state = try JSONDecoder().decode(EQState.self, from: Data(#"{"on":true}"#.utf8))
        #expect(state.on && state.settings == .flat && state.followsOutput)
        var full = EQState()
        full.on = true
        full.choose("builtin.treble")
        full.assign(pods, to: "builtin.treble")
        let back = try JSONDecoder().decode(EQState.self, from: JSONEncoder().encode(full))
        #expect(back == full)
    }
}
