import Foundation

var failures = 0
func check(_ ok: Bool, _ name: String) { if !ok { print("FAIL \(name)"); failures += 1 } }

check(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "lyrics-plus", loaded: []) == nil,
      "a module that keeps the name it was added under loads")
check(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "lyrics-plus", loaded: ["youtube-music-direct"]) == nil,
      "a module loads next to modules with other names")
check(ModuleMoves.reloadProblem(saved: "m1", declared: "m2", loaded: []) != nil,
      "a module that changed its name since it was added does not load")
check(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "youtube-music-direct", loaded: ["youtube-music-direct"]) != nil,
      "a module cannot take over the name of a module already loaded")
check(ModuleMoves.reloadProblem(saved: "lyrics-plus", declared: "youtube-music-direct", loaded: []) != nil,
      "a module cannot take the name of a module that loads after it")
check(ModuleMoves.reloadProblem(saved: "a", declared: "a", loaded: ["a"]) != nil,
      "a second saved module with a name already loaded does not load")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: module reload id")
