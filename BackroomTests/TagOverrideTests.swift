import XCTest
@testable import Backroom

final class TagOverrideTests: XCTestCase {
    private let oldKey = "/var/mobile/Containers/Data/Application/A/Documents/x.mp3"

    func testTheCurrentKeyBeatsAnOldOne() {
        let raw: [String: DatabaseStore.TagOverride] = [
            "Documents/x.mp3": .init(title: "New"),
            oldKey: .init(title: "Old", genre: "Rock"),
        ]
        XCTAssertEqual(DatabaseStore.canonicalOverrides(raw)["Documents/x.mp3"]?.title, "New")
    }

    func testUnmergeRemovesAnEditThatHeldOnlyTheMerge() {
        let record = DatabaseStore.MergeRecord(id: "m", targetTitle: "Merged", targetArtist: nil,
                                               members: [.init(key: "Documents/x.mp3")], createdAt: Date(timeIntervalSince1970: 0))
        let updates = DatabaseStore.unmergeUpdates(record, overrides: ["Documents/x.mp3": .init(albumTitle: "Merged")])
        XCTAssertEqual(Array(updates.keys), ["Documents/x.mp3"])
        XCTAssertEqual(updates["Documents/x.mp3"], .some(nil))
    }

    func testClearingAnEditBringsBackTheFilesOwnTags() {
        let url = URL(fileURLWithPath: "/Music/Artist/Original/01 Song.mp3")
        var file = MediaItem(id: "local.\(url.path)", title: "Song", artistName: "Artist", albumTitle: "Original", albumArtistName: nil,
                             duration: 200, artworkURL: nil, source: .localFile(fileURL: url))
        let own = DatabaseStore.OwnTags(file)
        file.albumTitle = "Merged"
        file.title = "Typed"
        let row = DatabaseStore.StoredEntry(modified: 0, item: file, version: DatabaseStore.databaseVersion, ownTags: own)
        let cleared = DatabaseStore.reapplying(row, overrides: [:]).item
        XCTAssertEqual(cleared.albumTitle, "Original")
        XCTAssertEqual(cleared.title, "Song")
        let edited = DatabaseStore.reapplying(row, overrides: [DatabaseStore.overrideKey(for: file): .init(albumTitle: "Other")]).item
        XCTAssertEqual(edited.albumTitle, "Other")
        XCTAssertEqual(edited.title, "Song")
    }

    private func row(_ title: String, source: TrackSource) -> DatabaseStore.StoredEntry {
        let item = MediaItem(id: "row.\(title)", title: title, artistName: "Artist", albumTitle: "Album", albumArtistName: nil,
                             duration: 200, artworkURL: nil, source: source)
        return DatabaseStore.StoredEntry(modified: 0, item: item, version: DatabaseStore.databaseVersion, ownTags: DatabaseStore.OwnTags(item))
    }

    func testLaunchCleanUpLeavesTypedAndStreamedTitlesAlone() {
        let url = URL(fileURLWithPath: "/Music/Artist/Album/Home.mp3")
        let typed = row("05 - Home", source: .localFile(fileURL: url))
        let streamed = row("05 - Away", source: .catalogTrack(provider: "apple", trackID: "1", streamURL: URL(string: "https://example.com/1")!))
        let entries = ["typed": typed, "streamed": streamed]
        let overrides = [DatabaseStore.overrideKey(for: typed.item): DatabaseStore.TagOverride(title: "05 - Home")]
        let cleaned = DatabaseStore.trackNumberCleanup(entries, overrides: overrides) ?? entries
        XCTAssertEqual(cleaned["typed"]?.item.title, "05 - Home")
        XCTAssertEqual(cleaned["streamed"]?.item.title, "05 - Away")
    }

    func testLaunchCleanUpStillCutsAFileNamesTrackNumber() {
        let plain = row("03 - Song", source: .localFile(fileURL: URL(fileURLWithPath: "/Music/Artist/Album/03 - Song.mp3")))
        let cleaned = DatabaseStore.trackNumberCleanup(["plain": plain], overrides: [:])
        XCTAssertEqual(cleaned?["plain"]?.item.title, "Song")
        XCTAssertEqual(cleaned.flatMap { DatabaseStore.reapplying($0["plain"]!, overrides: [:]).item.title }, "Song")
    }

    private func intro(in album: String) -> MediaItem {
        let url = URL(fileURLWithPath: "/Music/Artist/\(album)/01 - Intro.mp3")
        return MediaItem(id: "local.\(url.path)", title: "Intro", artistName: "Artist", albumTitle: album, albumArtistName: nil,
                         duration: 60, artworkURL: nil, source: .localFile(fileURL: url))
    }

    func testASameNamedFileInAnotherAlbumKeepsItsOwnTags() {
        let edits = [DatabaseStore.overrideKey(for: intro(in: "A")): DatabaseStore.TagOverride(albumTitle: "Album A")]
        let other = DatabaseStore.applyingOverride(to: intro(in: "B"), overrides: edits, fileExists: { _ in true })
        XCTAssertEqual(other.albumTitle, "B")
    }

    func testAMovedFileStillFollowsItsEdit() {
        let edits = [DatabaseStore.overrideKey(for: intro(in: "A")): DatabaseStore.TagOverride(albumTitle: "Album A")]
        let moved = DatabaseStore.applyingOverride(to: intro(in: "B"), overrides: edits, fileExists: { _ in false })
        XCTAssertEqual(moved.albumTitle, "Album A")
    }
}
