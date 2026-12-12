import Foundation
import Testing
@testable import BackroomCore

struct PlaylistHistoryModelTests {
    private let day = Date(timeIntervalSince1970: 1_765_000_000)

    private func revision(_ name: String?, count: Int = 3, parent: UUID? = nil) -> RevisionHeader {
        RevisionHeader(id: UUID(), playlistID: UUID(), parent: parent, operation: UUID(), at: day, chunk: "c",
                       count: count, name: name, depth: 0, contentHash: "", sequenceHash: "")
    }

    private func operation(_ kind: LibraryOperation.Kind, added: Int = 0) -> LibraryOperation {
        LibraryOperation(id: UUID(), kind: kind, at: day, revisions: [], playlists: [],
                         summary: OperationSummary(playlist: "Mix", added: added))
    }

    private func item(_ id: String) -> MediaItem {
        MediaItem(id: id, title: id, artistName: "A", albumTitle: nil, albumArtistName: nil, duration: nil,
                  artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: id))
    }

    @Test func nameSkipsDeletedVersionsThenFallsBack() {
        #expect(PlaylistHistoryModel.name(revisions: [revision(nil), revision("Mix")], lastLive: revision("Old")) == "Mix",
                "the newest live version names the playlist")
        #expect(PlaylistHistoryModel.name(revisions: [revision(nil)], lastLive: revision("Old")) == "Old",
                "a deleted playlist takes its last live name")
        #expect(PlaylistHistoryModel.name(revisions: [], lastLive: nil) == "Playlist", "no name at all says Playlist")
    }

    @Test func deletedOnlyWhenTheNewestVersionIsDeleted() {
        #expect(PlaylistHistoryModel.isDeleted([revision(nil), revision("Mix")]), "newest deleted")
        #expect(!PlaylistHistoryModel.isDeleted([revision("Mix"), revision(nil)]), "older deleted only")
        #expect(!PlaylistHistoryModel.isDeleted([]), "no versions is not deleted")
    }

    @Test func loadingRowOnlyWhileMoreVersionsLoad() {
        #expect(PlaylistHistoryModel.showsLoadingRow(versionsLoaded: false, revisions: [revision("Mix")]), "loading with rows")
        #expect(!PlaylistHistoryModel.showsLoadingRow(versionsLoaded: true, revisions: [revision("Mix")]), "loaded")
        #expect(!PlaylistHistoryModel.showsLoadingRow(versionsLoaded: false, revisions: []), "nothing to follow")
    }

    @Test func snapshotLineDropsAMissingCount() {
        let stamp = HistoryText.stamp(day)
        #expect(PlaylistHistoryModel.snapshotLine(at: day, songs: 2) == stamp + " · 2 songs", "stamp and count")
        #expect(PlaylistHistoryModel.snapshotLine(at: day, songs: nil) == stamp, "no header leaves only the stamp")
    }

    @Test func deletedLineCapitalizesTheDay() {
        #expect(PlaylistHistoryModel.deletedLine(at: day)
                == "\(HistoryText.shortDay(day).capitalized) at \(HistoryText.time(day))", "day at time")
    }

    @Test func currentVersionLeadsWithItsAction() {
        let line = PlaylistHistoryModel.version(revision("Mix", count: 5), operation: operation(.add, added: 2),
                                                parentCount: 3, isCurrent: true)
        #expect(line.title == "Current Version", "current title")
        #expect(line.line == "Added 2 songs · 5 songs", "current line starts with the action")
        #expect(line.delta == 2, "delta from the parent")
        #expect(line.kind == .add, "kind for the icon")
    }

    @Test func olderVersionLeadsWithItsTime() {
        let line = PlaylistHistoryModel.version(revision("Mix", count: 1), operation: nil, parentCount: nil, isCurrent: false)
        #expect(line.title == "Saved", "no operation says Saved")
        #expect(line.line == HistoryText.stamp(day) + " · 1 song", "older line starts with the time")
        #expect(line.delta == 1, "no parent counts every song as new")
        #expect(line.kind == nil, "no operation has no kind")
        #expect(PlaylistHistoryModel.version(revision("Mix", count: 1), operation: nil, parentCount: 4,
                                             isCurrent: false).delta == -3, "fewer songs than the parent")
    }

    @Test func comparisonPicksOneSection() {
        #expect(PlaylistHistoryModel.comparison(isCurrent: true, playlistExists: false, isSame: false) == .current, "current first")
        #expect(PlaylistHistoryModel.comparison(isCurrent: false, playlistExists: false, isSame: true) == .deleted, "deleted next")
        #expect(PlaylistHistoryModel.comparison(isCurrent: false, playlistExists: true, isSame: nil) == .pending, "still comparing")
        #expect(PlaylistHistoryModel.comparison(isCurrent: false, playlistExists: true, isSame: true) == .same, "same")
        #expect(PlaylistHistoryModel.comparison(isCurrent: false, playlistExists: true, isSame: false) == .differs, "differs")
    }

    @Test func restoreEffectEndsWithTheUndoNote() {
        #expect(PlaylistHistoryModel.restoreEffect(nil) == "You can undo it right after.", "deleted playlist")
        #expect(PlaylistHistoryModel.restoreEffect("Restoring brings back 1 song.")
                == "Restoring brings back 1 song. You can undo it right after.", "after the effect")
    }

    @Test func songsComingBackAreMarkedAndAddedBackOnlyOnALiveOlderVersion() {
        let back: Set<String> = ["a"]
        #expect(PlaylistHistoryModel.versionDetail("a", comingBack: back, isCurrent: false) == "Not in playlist now", "marked")
        #expect(PlaylistHistoryModel.versionDetail("b", comingBack: back, isCurrent: false) == nil, "still in the playlist")
        #expect(PlaylistHistoryModel.versionDetail("a", comingBack: back, isCurrent: true) == nil, "current version")
        #expect(PlaylistHistoryModel.addsBack("a", comingBack: back, isCurrent: false, playlistExists: true), "adds back")
        #expect(!PlaylistHistoryModel.addsBack("b", comingBack: back, isCurrent: false, playlistExists: true), "not leaving")
        #expect(!PlaylistHistoryModel.addsBack("a", comingBack: back, isCurrent: true, playlistExists: true), "current")
        #expect(!PlaylistHistoryModel.addsBack("a", comingBack: back, isCurrent: false, playlistExists: false), "deleted")
    }

    @Test func unavailableCountsSongsNotOnThePhone() {
        #expect(PlaylistHistoryModel.unavailable(["a", "b", "a", "c"], available: ["b"]) == 3, "each missing row counts")
        #expect(PlaylistHistoryModel.unavailable([], available: []) == 0, "empty")
    }

    @Test func renamedFromOnlyWhenTheNameChanged() {
        #expect(PlaylistHistoryModel.renamedFrom(previous: "Old", now: "Mix") == "Old", "renamed")
        #expect(PlaylistHistoryModel.renamedFrom(previous: "Mix", now: "Mix") == nil, "same name")
    }

    @Test func playQueueKeepsVersionOrderAndOnlyPlayableSongs() {
        let items = ["a": item("a"), "b": item("b"), "c": item("c")]
        let queue = PlaylistHistoryModel.playQueue(["c", "x", "a", "b"], items: items, available: ["a", "c"])
        #expect(queue.map(\.id) == ["c", "a"], "order kept, unknown and unavailable dropped")
    }

    @Test func previewCutsUntilExpanded() {
        #expect(HistoryPreview.shown([1, 2, 3], preview: 2, expanded: false) == [1, 2], "cut to the preview")
        #expect(HistoryPreview.shown([1, 2, 3], preview: 2, expanded: true) == [1, 2, 3], "expanded shows all")
        #expect(HistoryPreview.shown([1, 2], preview: 2, expanded: false) == [1, 2], "exactly the preview")
        #expect(HistoryPreview.hasMore(3, preview: 2), "more than the preview")
        #expect(!HistoryPreview.hasMore(2, preview: 2), "exactly the preview has no Show All")
    }
}
