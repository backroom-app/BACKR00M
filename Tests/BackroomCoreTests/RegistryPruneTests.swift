import Foundation
import Testing
@testable import BackroomCore

struct RegistryPruneTests {
    @Test func keepingLive() {
        let registry = [
            "16*29\u{0}playboi carti": 1,
            "16*29\u{0}playboi carti, lil uzi vert": 2,
            "16*29\u{0}playboi carti, lil uzi vert, gunna": 3,
            "die lit\u{0}playboi carti": 4,
        ]
        let live: Set<String> = ["16*29\u{0}playboi carti", "die lit\u{0}playboi carti"]
        #expect(RegistryPrune.keepingLive(registry, liveKeys: live)
                == ["16*29\u{0}playboi carti": 1, "die lit\u{0}playboi carti": 4],
                "old artist-variant copies of an album are dropped")
        #expect(RegistryPrune.keepingLive(registry, liveKeys: []) == registry,
                "an empty library never wipes the covers")
    }

    @Test func listed() {
        #expect(RegistryPrune.listed(["b", "old", "a"], withRows: ["a", "b"]) == ["a", "b"],
                "the artwork list shows only albums with songs, in key order")
        #expect(RegistryPrune.listed(["old"], withRows: []) == [], "an album with no songs is not listed")
    }
}
