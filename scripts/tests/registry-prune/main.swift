import Foundation

var failures = 0
func expect(_ actual: [String: Int], _ expected: [String: Int], _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual.keys.sorted()), expected \(expected.keys.sorted())"); failures += 1 }
}

let registry = [
    "16*29\u{0}playboi carti": 1,
    "16*29\u{0}playboi carti, lil uzi vert": 2,
    "16*29\u{0}playboi carti, lil uzi vert, gunna": 3,
    "die lit\u{0}playboi carti": 4,
]
let live: Set<String> = ["16*29\u{0}playboi carti", "die lit\u{0}playboi carti"]
expect(RegistryPrune.keepingLive(registry, liveKeys: live),
       ["16*29\u{0}playboi carti": 1, "die lit\u{0}playboi carti": 4],
       "old artist-variant copies of an album are dropped")
expect(RegistryPrune.keepingLive(registry, liveKeys: []), registry,
       "an empty library never wipes the covers")

func expectList(_ actual: [String], _ expected: [String], _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
expectList(RegistryPrune.listed(["b", "old", "a"], withRows: ["a", "b"]), ["a", "b"],
           "the artwork list shows only albums with songs, in key order")
expectList(RegistryPrune.listed(["old"], withRows: []), [], "an album with no songs is not listed")

if failures > 0 { print("\(failures) failed"); exit(1) }
print("ok: registry prune")
