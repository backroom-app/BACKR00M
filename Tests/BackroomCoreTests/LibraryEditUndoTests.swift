import Foundation
import Testing
@testable import BackroomCore

struct LibraryEditUndoTests {
    private let known: [String: String?] = ["a": "Old A", "b": nil, "c": "Same"]

    private func before(_ id: String) -> String?? {
        known[id]
    }

    @Test func reverting() {
        let edits: [String: String?] = ["a": "New A", "b": "New B", "c": "Same", "gone": "X"]
        let revert = LibraryEditUndo.reverting(edits, before: before)
        #expect(revert == ["a": "Old A", "b": String?.none], "each changed song goes back to what it had, a song with no edit before goes back to none: \(revert)")
        #expect(revert["c"] == nil, "a song the edit left as it was is not touched by the undo")
        #expect(revert["gone"] == nil, "a song the library does not know is left out, since what it had is not known")
        #expect(LibraryEditUndo.reverting(["c": "Same"], before: before).isEmpty, "an edit that changes nothing has nothing to undo")
    }

    @Test func kinds() {
        let edits: [String: String?] = ["a": "New A", "b": nil]
        #expect(LibraryEditUndo.kind(of: edits, reverting: ["a": "Old A"]) == .tags(songs: 1), "a changed song counts as a tag edit")
        #expect(LibraryEditUndo.kind(of: ["a": nil, "b": nil], reverting: ["a": "Old A", "b": "Old B"]) == .reset(songs: 2),
                "clearing every song's edits is Reset to File Tags")
        #expect(LibraryEditUndo.kind(of: edits, reverting: ["a": "Old A", "b": "Old B"]) == .tags(songs: 2),
                "an edit that clears one song and changes another is a tag edit")
        #expect(LibraryEditUndo.kind(of: edits, reverting: [String: String?]()) == nil, "nothing to undo offers nothing")
    }

    @Test func cover() {
        #expect(LibraryEditUndo.isCover(.tags(songs: 2), songs: ["s1", "s2"], album: ["s1", "s2", "s3"]),
                "a tag edit of only that album's songs just before its new cover is the cover change")
        #expect(!LibraryEditUndo.isCover(.tags(songs: 2), songs: ["s1", "x"], album: ["s1", "s2"]),
                "a tag edit that reaches past the album is not its cover change")
        #expect(!LibraryEditUndo.isCover(.reset(songs: 1), songs: ["s1"], album: ["s1"]), "a reset is never relabeled as a cover")
        #expect(!LibraryEditUndo.isCover(.tags(songs: 0), songs: [], album: ["s1"]), "an edit of no songs is not a cover change")
    }

    @Test func texts() {
        #expect(LibraryEditUndo.text(.tags(songs: 1)).text == "Tags changed")
        #expect(LibraryEditUndo.text(.tags(songs: 3)).text == "Tags changed on 3 songs")
        #expect(LibraryEditUndo.text(.reset(songs: 1)).text == "Reset to file tags")
        #expect(LibraryEditUndo.text(.reset(songs: 12)).text == "12 songs reset to file tags")
        #expect(LibraryEditUndo.text(.cover).text == "Cover changed")
        #expect(LibraryEditUndo.text(.merge(albums: 1, title: "Blue")).text == "Album merged into Blue")
        #expect(LibraryEditUndo.text(.merge(albums: 2, title: "Blue")).text == "2 albums merged into Blue")
    }
}
