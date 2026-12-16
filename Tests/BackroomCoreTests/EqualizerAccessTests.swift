import Foundation
import Testing
@testable import BackroomCore

struct EqualizerAccessTests {
    private var boosted: EQState {
        var state = EQState()
        state.on = true
        state.choose("builtin.bass")
        return state
    }

    @Test func anUnlockedEqualizerPlaysItsSettings() {
        let plan = EQAccess.plays(boosted, unlocked: true, comparing: false)
        #expect(!plan.isBypass && plan.bands == boosted.settings.activeBands)
    }

    @Test func aLapsedPlanBypassesAndKeepsTheSettings() {
        let state = boosted
        #expect(EQAccess.plays(state, unlocked: false, comparing: false).isBypass, "a lapsed plan still shapes the sound")
        #expect(state.on && state.presetID == "builtin.bass", "a lapsed plan throws the user's settings away")
        #expect(!EQAccess.plays(state, unlocked: true, comparing: false).isBypass, "the settings do not come back with the plan")
    }

    @Test func comparingOrSwitchedOffBypasses() {
        #expect(EQAccess.plays(boosted, unlocked: true, comparing: true).isBypass)
        var off = boosted
        off.on = false
        #expect(EQAccess.plays(off, unlocked: true, comparing: false).isBypass)
    }

    @Test func onlyAnUnlockedEqualizerCanBeChanged() {
        #expect(EQAccess.edits(unlocked: true) && !EQAccess.edits(unlocked: false), "a free user can edit the equalizer")
    }
}
