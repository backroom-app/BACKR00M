import Foundation
import Testing
@testable import BackroomCore

struct LyricReloadTests {
    @Test func markAfterLookingAgain() {
        #expect(LyricReload.after(sheets: 2, unreachable: false) == .found, "lyrics found shows the check")
        #expect(LyricReload.after(sheets: 0, unreachable: false) == .none, "nothing found shows the X")
        #expect(LyricReload.after(sheets: 0, unreachable: true) == .none, "a failed look shows the X")
        #expect(LyricReload.after(sheets: 1, unreachable: true) == .found, "a sheet from one source still counts")
    }

    @Test func symbols() {
        #expect(LyricReload.ready.symbol == "arrow.clockwise")
        #expect(LyricReload.looking.symbol == "arrow.clockwise", "looking keeps the reload arrow, never grayed")
        #expect(LyricReload.found.symbol == "checkmark")
        #expect(LyricReload.none.symbol == "xmark")
        #expect(LyricReload.found.settles && LyricReload.none.settles, "the check and the X fade back to reload")
        #expect(!LyricReload.ready.settles && !LyricReload.looking.settles)
    }

    @Test func sheetShowsOnlyOnItsOwnSong() {
        #expect(LyricReload.shows("SS words", heldFor: "ss", current: "ss") == "SS words")
        #expect(LyricReload.shows("SS words", heldFor: "ss", current: "other") == nil, "SS's lyrics never show on another song")
        #expect(LyricReload.shows("SS words", heldFor: nil, current: "ss") == nil)
        #expect(LyricReload.shows("SS words", heldFor: "ss", current: nil) == nil)
    }
}
