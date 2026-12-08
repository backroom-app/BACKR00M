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

    private struct ZipEntry {
        let name: String
        let method: UInt16
        let data: [UInt8]
        let size: Int
    }

    private func zip(_ entries: [ZipEntry]) -> Data {
        func le16(_ v: Int) -> [UInt8] { [UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF)] }
        func le32(_ v: Int) -> [UInt8] { le16(v & 0xFFFF) + le16((v >> 16) & 0xFFFF) }
        var out: [UInt8] = []
        var central: [UInt8] = []
        for entry in entries {
            let name = Array(entry.name.utf8)
            let offset = out.count
            out += le32(0x04034b50) + le16(20) + le16(0) + le16(Int(entry.method)) + le16(0) + le16(0) + le32(0)
            out += le32(entry.data.count) + le32(entry.size) + le16(name.count) + le16(0) + name + entry.data
            central += le32(0x02014b50) + le16(20) + le16(20) + le16(0) + le16(Int(entry.method)) + le16(0) + le16(0)
            central += le32(0) + le32(entry.data.count) + le32(entry.size) + le16(name.count) + le16(0) + le16(0)
            central += le16(0) + le16(0) + le32(0) + le32(offset) + name
        }
        let centralOffset = out.count
        out += central
        out += le32(0x06054b50) + le16(0) + le16(0) + le16(entries.count) + le16(entries.count)
        out += le32(central.count) + le32(centralOffset) + le16(0)
        return Data(out)
    }

    func testZipSongThatDoesNotUnpackFullyIsNotCountedOrSaved() throws {
        let source = try folder()
        let target = try folder()
        let good = Array("stored song bytes".utf8)
        let shortDeflate: [UInt8] = [0x01, 0x03, 0x00, 0xFC, 0xFF] + Array("abc".utf8)
        let archive = source.appendingPathComponent("album.zip")
        try zip([
            ZipEntry(name: "good.mp3", method: 0, data: good, size: good.count),
            ZipEntry(name: "short.mp3", method: 8, data: shortDeflate, size: 100),
        ]).write(to: archive)
        XCTAssertEqual(try LibraryScanner.extractZIPArchive(at: archive, into: target), 1)
        XCTAssertFalse(FileManager.default.fileExists(atPath: target.appendingPathComponent("short.mp3").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: target.appendingPathComponent("good.mp3").path))
    }
}
