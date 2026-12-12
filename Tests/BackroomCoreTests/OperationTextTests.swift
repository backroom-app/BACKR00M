import Foundation
import Testing
@testable import BackroomCore

struct OperationTextTests {
    private func summary(_ playlist: String = "Mix", other: String? = nil, old: String? = nil,
                         added: Int = 0, removed: Int = 0, moved: Int = 0, label: String? = nil) -> OperationSummary {
        OperationSummary(playlist: playlist, otherPlaylist: other, oldName: old, added: added, removed: removed, moved: moved, label: label)
    }

    private func op(_ kind: LibraryOperation.Kind, _ summary: OperationSummary, undone: LibraryOperation.Kind? = nil) -> LibraryOperation {
        LibraryOperation(id: UUID(), kind: kind, at: Date(), revisions: [], playlists: [], summary: summary, undoneKind: undone)
    }

    @Test func songCountIsSingularOnlyForOne() {
        #expect(OperationText.songs(1) == "1 song", "one song is singular")
        #expect(OperationText.songs(0) == "0 songs", "zero songs is plural")
        #expect(OperationText.songs(2) == "2 songs", "two songs is plural")
    }

    @Test func describeNamesThePlaylistInCurlyQuotes() {
        #expect(OperationText.describe(.baseline, summary()) == "Started keeping history for “Mix”", "baseline text")
        #expect(OperationText.describe(.delete, summary()) == "Deleted “Mix”", "delete text")
        #expect(OperationText.describe(.edit, summary()) == "Edited “Mix”", "edit text")
        #expect(OperationText.describe(.create, summary()) == "Created “Mix”", "create with no songs")
        #expect(OperationText.describe(.create, summary(added: 1)) == "Created “Mix” with 1 song", "create with one song")
        #expect(OperationText.describe(.rename, summary("December", old: "Mix")) == "Renamed “Mix” to “December”", "rename text")
        #expect(OperationText.describe(.rename, summary("December")) == "Renamed “” to “December”", "rename with no old name stays readable")
        #expect(OperationText.describe(.add, summary(added: 30)) == "Added 30 songs to “Mix”", "add text")
        #expect(OperationText.describe(.remove, summary(removed: 1)) == "Removed 1 song from “Mix”", "remove text")
        #expect(OperationText.describe(.move, summary("Road", added: 3)) == "Moved 3 songs to “Road”", "move text")
    }

    @Test func reorderOfOneSongSaysMoved() {
        #expect(OperationText.describe(.reorder, summary(moved: 1)) == "Moved a song in “Mix”", "one moved song")
        #expect(OperationText.describe(.reorder, summary(moved: 2)) == "Reordered 2 songs in “Mix”", "two moved songs")
        #expect(OperationText.describe(.reorder, summary(moved: 0)) == "Reordered 0 songs in “Mix”", "zero moved songs is not the single form")
        #expect(OperationText.action(op(.reorder, summary(moved: 1))) == "Moved a song", "short one moved song")
        #expect(OperationText.action(op(.reorder, summary(moved: 5))) == "Reordered 5 songs", "short many moved songs")
    }

    @Test func restoreUsesTheLabelWhenThereIsOne() {
        #expect(OperationText.describe(.restore, summary(label: "Before trip")) == "Restored “Mix” to Before trip", "restore with a label")
        #expect(OperationText.describe(.restore, summary()) == "Restored a previous version of “Mix”", "restore with no label")
        #expect(OperationText.action(op(.restore, summary(label: "Before trip"))) == "Restored to Before trip", "short restore with a label")
        #expect(OperationText.action(op(.restore, summary())) == "Restored an earlier version", "short restore with no label")
    }

    @Test func undoNamesWhatWasUndone() {
        let expected: [(LibraryOperation.Kind?, String)] = [
            (.create, "creating a playlist"), (.delete, "deleting a playlist"), (.rename, "a rename"), (.add, "an addition"),
            (.remove, "a removal"), (.reorder, "a reorder"), (.move, "a move"), (.restore, "a restore"), (.undo, "an undo"),
            (.edit, "a change"), (.baseline, "a change"), (nil, "a change")
        ]
        for (kind, verb) in expected {
            #expect(OperationText.describe(.undo, summary(), undoneKind: kind).text == "Undid \(verb) in “Mix”", "undo of \(String(describing: kind))")
        }
        #expect(OperationText.describe(op(.undo, summary(), undone: .move)) == "Undid a move in “Mix”", "the operation form reads its own undone kind")
    }

    @Test func shortActionLines() {
        #expect(OperationText.action(op(.baseline, summary())) == "History started", "short baseline")
        #expect(OperationText.action(op(.create, summary())) == "Created", "short create")
        #expect(OperationText.action(op(.create, summary(added: 4))) == "Created with 4 songs", "short create with songs")
        #expect(OperationText.action(op(.delete, summary())) == "Deleted", "short delete")
        #expect(OperationText.action(op(.rename, summary("B", old: "A"))) == "Renamed from “A”", "short rename")
        #expect(OperationText.action(op(.add, summary(added: 1))) == "Added 1 song", "short add")
        #expect(OperationText.action(op(.remove, summary(removed: 2))) == "Removed 2 songs", "short remove")
        #expect(OperationText.action(op(.edit, summary())) == "Edited", "short edit")
    }

    @Test func moveSaysWhereFromWhenKnown() {
        #expect(OperationText.action(op(.move, summary("Road", other: "Gym", added: 3))) == "3 songs moved from “Gym”", "move with a source")
        #expect(OperationText.action(op(.move, summary("Road", added: 3))) == "3 songs moved here", "move with no source")
    }

    @Test func shortUndoLineDependsOnWhatWasUndone() {
        #expect(OperationText.action(op(.undo, summary(added: 2), undone: .remove)) == "Put back 2 songs", "undoing a removal that put songs back")
        #expect(OperationText.action(op(.undo, summary(added: 0), undone: .remove)) == "Undid a removal", "undoing a removal that put nothing back")
        #expect(OperationText.action(op(.undo, summary(removed: 1), undone: .add)) == "Took out 1 song", "undoing an addition that took songs out")
        #expect(OperationText.action(op(.undo, summary(removed: 0), undone: .add)) == "Undid an addition", "undoing an addition that took nothing out")
        #expect(OperationText.action(op(.undo, summary(added: 2, removed: 5), undone: .move)) == "Moved 5 songs back", "undoing a move counts the larger side")
        #expect(OperationText.action(op(.undo, summary(added: 6, removed: 1), undone: .move)) == "Moved 6 songs back", "undoing a move counts the added side when larger")
        #expect(OperationText.action(op(.undo, summary(), undone: .rename)) == "Undid a rename", "undoing a rename")
        #expect(OperationText.action(op(.undo, summary(), undone: nil)) == "Undid a change", "undoing an unknown kind")
    }

    @Test func undoneNotes() {
        let expected: [(LibraryOperation.Kind, String)] = [
            (.remove, "Songs put back"), (.add, "Songs taken out"), (.move, "Moved back"), (.rename, "Name changed back"),
            (.delete, "Playlist brought back"), (.create, "Playlist removed"), (.reorder, "Order put back"),
            (.restore, "Changed back"), (.edit, "Changed back"), (.undo, "Changed back"), (.baseline, "Changed back")
        ]
        for (kind, note) in expected {
            #expect(OperationText.undoneNote(kind) == note, "undone note for \(kind)")
        }
    }

    @Test func countsShowOnlyNonZeroSides() {
        #expect(OperationText.counts(summary(added: 30, removed: 2)) == "+30 −2", "both sides")
        #expect(OperationText.counts(summary(added: 3)) == "+3", "added only")
        #expect(OperationText.counts(summary(removed: 1)) == "−1", "removed only")
        #expect(OperationText.counts(summary(moved: 4)) == nil, "moved songs show no count")
        #expect(OperationText.counts(summary()) == nil, "nothing changed shows no count")
    }

    @Test func detailLines() {
        #expect(OperationText.detail(summary()).isEmpty, "an untouched summary has no detail")
        #expect(OperationText.detail(summary("B", old: "A")) == ["Name: A → B"], "a rename shows both names")
        #expect(OperationText.detail(summary("B", old: "B")).isEmpty, "an unchanged name shows nothing")
        #expect(OperationText.detail(summary(other: "Gym", added: 1, removed: 2, moved: 3)) == ["From Gym", "1 song added", "2 songs removed", "3 songs moved"], "every part shows in order")
    }
}
