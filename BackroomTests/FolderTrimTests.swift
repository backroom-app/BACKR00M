import XCTest
@testable import Backroom

final class FolderTrimTests: XCTestCase {
    private func entry(_ name: String, size: Int, age: TimeInterval) -> FolderTrim.Entry {
        FolderTrim.Entry(url: URL(fileURLWithPath: "/tmp/\(name)"), size: size,
                         date: Date(timeIntervalSince1970: 1_000_000 - age))
    }

    func testOldestFilesGoUntilTheFolderFits() {
        let files = [entry("new", size: 40, age: 1), entry("old", size: 40, age: 3), entry("mid", size: 40, age: 2)]
        XCTAssertEqual(FolderTrim.evictions(files, limit: 100).map(\.lastPathComponent), ["old"])
    }

    func testKeptFilesAreNeverRemoved() {
        let files = [entry("old", size: 40, age: 3), entry("mid", size: 40, age: 2), entry("new", size: 40, age: 1)]
        let gone = FolderTrim.evictions(files, limit: 100, keeping: { $0.lastPathComponent == "old" })
        XCTAssertEqual(gone.map(\.lastPathComponent), ["mid"])
    }

    func testUnderTheLimitNothingGoes() {
        XCTAssertEqual(FolderTrim.evictions([entry("a", size: 10, age: 1)], limit: 100), [])
    }
}
