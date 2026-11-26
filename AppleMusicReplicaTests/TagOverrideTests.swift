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
}
