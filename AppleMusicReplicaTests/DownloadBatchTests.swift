import XCTest
@testable import Backroom

final class DownloadBatchTests: XCTestCase {
    private let first = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
    private let second = UUID(uuidString: "00000000-0000-0000-0000-000000000002")!

    func testTheStatusStaysWhileAnotherBatchRuns() {
        var lines = BatchStatusLines()
        lines.set("Downloading A (0/3)…", for: first)
        lines.set("Downloading B (0/2)…", for: second)
        lines.set(nil, for: first)
        XCTAssertEqual(lines.shown, "Downloading B (0/2)…")
        lines.set("Downloading B (1/2)…", for: second)
        XCTAssertEqual(lines.shown, "Downloading B (1/2)…")
        lines.set(nil, for: second)
        XCTAssertNil(lines.shown)
    }
}
