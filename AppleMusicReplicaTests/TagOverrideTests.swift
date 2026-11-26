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
}
