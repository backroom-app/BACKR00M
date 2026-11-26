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
}
