import XCTest
@testable import Backroom

final class LibraryImportTests: XCTestCase {
    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testImportingASecondSongWithTheSameNameKeepsBoth() throws {
        let library = try folder()
        let incoming = try folder().appendingPathComponent("01 - Intro.mp3")
        try Data("first album".utf8).write(to: library.appendingPathComponent("01 - Intro.mp3"))
        try Data("second album".utf8).write(to: incoming)
        let dest = FileManager.default.importDestination(for: incoming, in: library)
        XCTAssertEqual(dest?.lastPathComponent, "01 - Intro 2.mp3")
    }

    func testImportingTheSameFileAgainCopiesNothing() throws {
        let library = try folder()
        let incoming = try folder().appendingPathComponent("01 - Intro.mp3")
        try Data("same".utf8).write(to: library.appendingPathComponent("01 - Intro.mp3"))
        try Data("same".utf8).write(to: incoming)
        XCTAssertNil(FileManager.default.importDestination(for: incoming, in: library))
    }

    func testANewNameIsUsedAsIs() throws {
        let library = try folder()
        let incoming = try folder().appendingPathComponent("02 - Song.mp3")
        try Data("x".utf8).write(to: incoming)
        XCTAssertEqual(FileManager.default.importDestination(for: incoming, in: library)?.lastPathComponent, "02 - Song.mp3")
    }
}
