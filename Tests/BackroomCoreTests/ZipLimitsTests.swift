import Foundation
import Testing
@testable import BackroomCore

struct ZipLimitsTests {
    private struct Local {
        let name: String
        let method: Int
        let body: [UInt8]
        let size: Int
    }

    private struct Central {
        let name: String
        let method: Int
        let compressed: Int
        let size: Int
        let offset: Int
    }

    private static func le16(_ value: Int) -> [UInt8] { [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)] }
    private static func le32(_ value: Int) -> [UInt8] { (0..<4).map { UInt8((value >> (8 * $0)) & 0xFF) } }

    private static func localHeader(_ local: Local) -> [UInt8] {
        let name = Array(local.name.utf8)
        var out: [UInt8] = []
        out += Self.le32(0x04034b50)
        out += Self.le16(20)
        out += Self.le16(0)
        out += Self.le16(local.method)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le32(0)
        out += Self.le32(local.body.count)
        out += Self.le32(local.size)
        out += Self.le16(name.count)
        out += Self.le16(0)
        out += name
        out += local.body
        return out
    }

    private static func centralHeader(_ central: Central) -> [UInt8] {
        let name = Array(central.name.utf8)
        var out: [UInt8] = []
        out += Self.le32(0x02014b50)
        out += Self.le16(20)
        out += Self.le16(20)
        out += Self.le16(0)
        out += Self.le16(central.method)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le32(0)
        out += Self.le32(central.compressed)
        out += Self.le32(central.size)
        out += Self.le16(name.count)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le32(0)
        out += Self.le32(central.offset)
        out += name
        return out
    }

    private static func archive(_ locals: [Local], declared: Int? = nil, _ centrals: ([Int]) -> [Central]) -> Data {
        var out: [UInt8] = []
        var offsets: [Int] = []
        for local in locals {
            offsets.append(out.count)
            out += Self.localHeader(local)
        }
        let list = centrals(offsets)
        var directory: [UInt8] = []
        for central in list { directory += Self.centralHeader(central) }
        let start = out.count
        out += directory
        let total = declared ?? list.count
        out += Self.le32(0x06054b50)
        out += Self.le16(0)
        out += Self.le16(0)
        out += Self.le16(total)
        out += Self.le16(total)
        out += Self.le32(directory.count)
        out += Self.le32(start)
        out += Self.le16(0)
        return Data(out)
    }

    @Test func archiveLimits() {
            let keep: (String) -> Bool = { ["mp3", "jpg", "lrc"].contains(($0 as NSString).pathExtension.lowercased()) }
            func entries(_ data: Data) -> [ZIPDirectory.Entry]? { try? ZIPDirectory.entries(in: data, keeping: keep) }

            let song = Array("stored song bytes".utf8)
            let cover = [UInt8](repeating: 7, count: 40)
            let plain = Self.archive([
                Local(name: "good.mp3", method: 0, body: song, size: song.count),
                Local(name: "cover.jpg", method: 0, body: cover, size: cover.count),
                Local(name: "notes.pdf", method: 0, body: song, size: song.count),
            ]) { at in [
                Central(name: "Disc 1/good.mp3", method: 0, compressed: song.count, size: song.count, offset: at[0]),
                Central(name: "cover.jpg", method: 0, compressed: cover.count, size: cover.count, offset: at[1]),
                Central(name: "notes.pdf", method: 0, compressed: song.count, size: song.count, offset: at[2]),
            ] }
            let read = entries(plain)
            #expect(read?.map(\.path) == ["Disc 1/good.mp3", "cover.jpg"], "a normal archive lists its songs and art: \(String(describing: read?.map(\.path)))")
            #expect(read?.first?.size == song.count && read?.first?.data.count == song.count, "a stored song keeps its size")

            let body = [UInt8](repeating: 0, count: 16)
            let sameBody = Self.archive([Local(name: "a.mp3", method: 0, body: body, size: body.count)]) { at in
                (1...50).map { Central(name: "t/\($0).mp3", method: 0, compressed: body.count, size: body.count, offset: at[0]) }
            }
            let many = entries(sameBody)
            #expect(many == nil, "50 names pointing at one stored body are refused, got \(many?.count ?? 0) entries")

            let inner = Local(name: "b.mp3", method: 0, body: body, size: body.count)
            let outerBody = [UInt8](repeating: 1, count: 10) + Self.localHeader(inner) + [UInt8](repeating: 2, count: 10)
            let nested = Self.archive([Local(name: "a.mp3", method: 0, body: outerBody, size: outerBody.count)]) { at in [
                Central(name: "a.mp3", method: 0, compressed: outerBody.count, size: outerBody.count, offset: at[0]),
                Central(name: "b.mp3", method: 0, compressed: body.count, size: body.count, offset: at[0] + 30 + 5 + 10),
            ] }
            #expect(entries(nested) == nil, "an entry whose data sits inside another entry's data is refused")

            let mismatch = Self.archive([Local(name: "a.mp3", method: 0, body: body, size: 1_000_000)]) { at in [
                Central(name: "a.mp3", method: 0, compressed: body.count, size: 1_000_000, offset: at[0]),
            ] }
            #expect(entries(mismatch) == nil, "a stored entry whose two sizes differ is refused")

            let tiny = [UInt8](repeating: 3, count: 10)
            let bomb = Self.archive([Local(name: "a.mp3", method: 8, body: tiny, size: 20_000_000)]) { at in [
                Central(name: "a.mp3", method: 8, compressed: tiny.count, size: 20_000_000, offset: at[0]),
            ] }
            #expect(entries(bomb) == nil, "10 bytes that claim to unpack to 20 MB are refused")

            let small = Self.archive([Local(name: "a.lrc", method: 8, body: tiny, size: 5_000)]) { at in [
                Central(name: "a.lrc", method: 8, compressed: tiny.count, size: 5_000, offset: at[0]),
            ] }
            #expect(entries(small)?.count == 1, "a small file that packs down well still imports")

            let crowd = Self.archive([Local(name: "a.mp3", method: 0, body: body, size: body.count)], declared: 60_000) { at in [
                Central(name: "a.mp3", method: 0, compressed: body.count, size: body.count, offset: at[0]),
            ] }
            #expect(entries(crowd) == nil, "an archive that says it holds 60,000 entries is refused")
    }

    private static func overlapArchive(secondOverlapsFirstBy overlap: Int) -> Data {
        let body = [UInt8](repeating: 0x41, count: 10)
        var bytes = Self.localHeader(Local(name: "a.txt", method: 0, body: body, size: body.count))
        let secondAt = bytes.count - overlap
        bytes.removeLast(overlap)
        bytes += Self.localHeader(Local(name: "b.txt", method: 0, body: body, size: body.count))
        let directoryAt = bytes.count
        var directory = Self.centralHeader(Central(name: "a.txt", method: 0, compressed: body.count, size: body.count, offset: 0))
        directory += Self.centralHeader(Central(name: "b.txt", method: 0, compressed: body.count, size: body.count, offset: secondAt))
        bytes += directory
        bytes += Self.le32(0x06054b50) + Self.le16(0) + Self.le16(0) + Self.le16(2) + Self.le16(2)
        bytes += Self.le32(directory.count) + Self.le32(directoryAt) + Self.le16(0)
        return Data(bytes)
    }

    @Test func entriesSharingOneByteAreRefused() {
        #expect(throws: ZIPDirectory.Unreadable.self, "two entries overlapping by one byte are a hostile archive") {
            try ZIPDirectory.entries(in: Self.overlapArchive(secondOverlapsFirstBy: 1), keeping: { _ in true })
        }
    }

    @Test func entriesSharingManyBytesAreRefused() {
        #expect(throws: ZIPDirectory.Unreadable.self, "two entries overlapping by many bytes are refused") {
            try ZIPDirectory.entries(in: Self.overlapArchive(secondOverlapsFirstBy: 10), keeping: { _ in true })
        }
    }

    @Test func entriesTouchingEndToEndAreKept() throws {
        let entries = try ZIPDirectory.entries(in: Self.overlapArchive(secondOverlapsFirstBy: 0), keeping: { _ in true })
        #expect(entries.map(\.path) == ["a.txt", "b.txt"], "entries that touch without overlapping are both read")
    }

    @Test func entryCountLimit() {
        let keep: (String) -> Bool = { ($0 as NSString).pathExtension.lowercased() == "mp3" }
        let body = Array("stored song bytes".utf8)
        func declaring(_ total: Int) -> Data {
            Self.archive([Local(name: "a.mp3", method: 0, body: body, size: body.count)], declared: total) { at in [
                Central(name: "a.mp3", method: 0, compressed: body.count, size: body.count, offset: at[0]),
            ] }
        }
        let atLimit = try? ZIPDirectory.entries(in: declaring(ZIPDirectory.maxEntries), keeping: keep)
        #expect(atLimit?.map(\.path) == ["a.mp3"], "an archive that says it holds exactly 10,000 entries still imports its song")
        let pastLimit = try? ZIPDirectory.entries(in: declaring(ZIPDirectory.maxEntries + 1), keeping: keep)
        #expect(pastLimit == nil, "an archive that says it holds 10,001 entries is refused")
    }
}
