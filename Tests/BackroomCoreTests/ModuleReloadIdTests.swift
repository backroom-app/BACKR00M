import Foundation
import Testing
@testable import BackroomCore

struct ModuleReloadIdTests {
    @Test func reloadProblems() {
        #expect(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "lyrics-plus", loaded: []) == nil, "a module that keeps the name it was added under loads")
        #expect(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "lyrics-plus", loaded: ["youtube-music-direct"]) == nil, "a module loads next to modules with other names")
        #expect(ModuleMoves.reloadProblem(saved: "m1", declared: "m2", loaded: []) != nil, "a module that changed its name since it was added does not load")
        #expect(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "youtube-music-direct", loaded: ["youtube-music-direct"]) != nil, "a module cannot take over the name of a module already loaded")
        #expect(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "youtube-music-direct", loaded: []) != nil, "a module cannot take the name of a module that loads after it")
        #expect(ModuleMoves.reloadProblem(saved: "a", declared: "a", loaded: ["a"]) != nil, "a second saved module with a name already loaded does not load")
    }
}
