import Foundation

enum EQAccess {
    static func plays(_ state: EQState, unlocked: Bool, comparing: Bool) -> EQPlan {
        EQPlan(state.settings, on: state.on && unlocked && !comparing)
    }

    static func edits(unlocked: Bool) -> Bool {
        unlocked
    }
}
