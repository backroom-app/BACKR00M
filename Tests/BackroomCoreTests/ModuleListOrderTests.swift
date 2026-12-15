import Foundation
import Testing
@testable import BackroomCore

struct ModuleListOrderTests {
    let installed = ["web-catalog", "youtube-music-direct", "lyrics-plus", "soundcloud"]
    let streaming: Set<String> = ["youtube-music-direct", "soundcloud"]

    @Test func aModuleDraggedAcrossRolesStaysWhereItWasDropped() {
        let shown = ModuleRank.listOrder(installed, saved: ["web-catalog", "youtube-music-direct", "soundcloud", "lyrics-plus"], streaming: streaming)
        let dropped = ModuleRank.moving(shown, from: [3], to: 0)
        #expect(dropped == ["lyrics-plus", "web-catalog", "youtube-music-direct", "soundcloud"])
        #expect(ModuleRank.listOrder(installed, saved: dropped, streaming: streaming) == dropped,
                "the list redraws in the order it was dropped in, never regrouped by role (owner: can't reorder modules)")
    }

    @Test func eachRoleReadsItsOrderFromTheOneList() {
        let list = ["soundcloud", "web-catalog", "youtube-music-direct", "lyrics-plus"]
        #expect(ModuleRank.roleOrder(list, members: streaming) == ["soundcloud", "youtube-music-direct"],
                "dragging SoundCloud above YouTube Music makes it the player's first source")
        #expect(ModuleRank.roleOrder(list, members: ["lyrics-plus"]) == ["lyrics-plus"])
        #expect(ModuleRank.roleOrder(["youtube-music-direct", "web-catalog", "soundcloud"], members: streaming)
                == ["youtube-music-direct", "soundcloud"], "the list's order, not the names' order")
    }

    @Test func movingMatchesAListDrag() {
        let list = ["a", "b", "c", "d"]
        let drags: [([Int], Int, [String])] = [
            ([0], 4, ["b", "c", "d", "a"]), ([0], 2, ["b", "a", "c", "d"]), ([3], 0, ["d", "a", "b", "c"]),
            ([1, 2], 4, ["a", "d", "b", "c"]), ([2], 1, ["a", "c", "b", "d"]), ([1], 1, list), ([1], 2, list),
        ]
        for (from, to, expected) in drags {
            #expect(ModuleRank.moving(list, from: from, to: to) == expected, "move \(from) to \(to), as a list drag does")
        }
        #expect(ModuleRank.moving(list, from: [9], to: 0) == list, "an offset outside the list moves nothing")
    }

    @Test func newModulesJoinAfterTheSavedListWithYouTubeMusicLeadingTheNewStreams() {
        #expect(ModuleRank.listOrder(installed, saved: [], streaming: streaming)
                == ["youtube-music-direct", "soundcloud", "web-catalog", "lyrics-plus"])
        #expect(ModuleRank.listOrder(installed, saved: ["soundcloud", "gone", "soundcloud"], streaming: streaming)
                == ["soundcloud", "youtube-music-direct", "web-catalog", "lyrics-plus"],
                "a removed module drops out, a doubled one shows once")
    }

    @Test func theOldPerRoleOrdersBecomeTheFirstList() {
        #expect(ModuleRank.legacyList(roleOrders: [["web-catalog"], ["soundcloud", "youtube-music-direct"], [], ["web-catalog"]])
                == ["web-catalog", "soundcloud", "youtube-music-direct"],
                "a phone keeps the order it had before the one list")
    }
}
