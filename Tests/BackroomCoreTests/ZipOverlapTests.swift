import Foundation
import Testing
@testable import BackroomCore

struct ZipOverlapTests {
    private static func le16(_ value: Int) -> [UInt8] { [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)] }
    private static func le32(_ value: Int) -> [UInt8] { (0..<4).map { UInt8((value >> (8 * $0)) & 0xFF) } }

    private static func local(_ name: String, _ body: [UInt8]) -> [UInt8] {
        let nameBytes = Array(name.utf8)
        var out: [UInt8] = []
        out += le32(0x04034b50) + le16(20) + le16(0) + le16(0) + le16(0) + le16(0)
        out += le32(0) + le32(body.count) + le32(body.count)
        out += le16(nameBytes.count) + le16(0)
        out += nameBytes + body
        return out
    }

    private static func central(_ name: String, size: Int, offset: Int) -> [UInt8] {
        let nameBytes = Array(name.utf8)
        var out: [UInt8] = []
        out += le32(0x02014b50) + le16(20) + le16(20) + le16(0) + le16(0) + le16(0) + le16(0)
        out += le32(0) + le32(size) + le32(size)
        out += le16(nameBytes.count) + le16(0) + le16(0) + le16(0) + le16(0)
        out += le32(0) + le32(offset)
        out += nameBytes
        return out
    }

    private static func archive(secondOverlapsFirstBy overlap: Int) -> Data {
        let body = [UInt8](repeating: 0x41, count: 10)
        var bytes = local("a.txt", body)
        let firstEnd = bytes.count
        let secondAt = firstEnd - overlap
        bytes.removeLast(overlap)
        bytes += local("b.txt", body)
        let directoryAt = bytes.count
        var directory = central("a.txt", size: body.count, offset: 0)
        directory += central("b.txt", size: body.count, offset: secondAt)
        bytes += directory
        bytes += le32(0x06054b50) + le16(0) + le16(0) + le16(2) + le16(2)
        bytes += le32(directory.count) + le32(directoryAt) + le16(0)
        return Data(bytes)
    }

    @Test func entriesSharingOneByteAreRefused() {
        #expect(throws: ZIPDirectory.Unreadable.self, "two entries overlapping by one byte are a hostile archive") {
            try ZIPDirectory.entries(in: Self.archive(secondOverlapsFirstBy: 1), keeping: { _ in true })
        }
    }

    @Test func entriesSharingManyBytesAreRefused() {
        #expect(throws: ZIPDirectory.Unreadable.self, "two entries overlapping by many bytes are refused") {
            try ZIPDirectory.entries(in: Self.archive(secondOverlapsFirstBy: 10), keeping: { _ in true })
        }
    }

    @Test func entriesTouchingEndToEndAreKept() throws {
        let entries = try ZIPDirectory.entries(in: Self.archive(secondOverlapsFirstBy: 0), keeping: { _ in true })
        #expect(entries.map(\.path) == ["a.txt", "b.txt"], "entries that touch without overlapping are both read")
    }
}
