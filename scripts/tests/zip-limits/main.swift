import Foundation

struct Local {
    let name: String
    let method: Int
    let body: [UInt8]
    let size: Int
}

struct Central {
    let name: String
    let method: Int
    let compressed: Int
    let size: Int
    let offset: Int
}

func le16(_ value: Int) -> [UInt8] { [UInt8(value & 0xFF), UInt8((value >> 8) & 0xFF)] }
func le32(_ value: Int) -> [UInt8] { (0..<4).map { UInt8((value >> (8 * $0)) & 0xFF) } }

func localHeader(_ local: Local) -> [UInt8] {
    let name = Array(local.name.utf8)
    var out: [UInt8] = []
    out += le32(0x04034b50)
    out += le16(20)
    out += le16(0)
    out += le16(local.method)
    out += le16(0)
    out += le16(0)
    out += le32(0)
    out += le32(local.body.count)
    out += le32(local.size)
    out += le16(name.count)
    out += le16(0)
    out += name
    out += local.body
    return out
}

func centralHeader(_ central: Central) -> [UInt8] {
    let name = Array(central.name.utf8)
    var out: [UInt8] = []
    out += le32(0x02014b50)
    out += le16(20)
    out += le16(20)
    out += le16(0)
    out += le16(central.method)
    out += le16(0)
    out += le16(0)
    out += le32(0)
    out += le32(central.compressed)
    out += le32(central.size)
    out += le16(name.count)
    out += le16(0)
    out += le16(0)
    out += le16(0)
    out += le16(0)
    out += le32(0)
    out += le32(central.offset)
    out += name
    return out
}

func archive(_ locals: [Local], declared: Int? = nil, _ centrals: ([Int]) -> [Central]) -> Data {
    var out: [UInt8] = []
    var offsets: [Int] = []
    for local in locals {
        offsets.append(out.count)
        out += localHeader(local)
    }
    let list = centrals(offsets)
    var directory: [UInt8] = []
    for central in list { directory += centralHeader(central) }
    let start = out.count
    out += directory
    let total = declared ?? list.count
    out += le32(0x06054b50)
    out += le16(0)
    out += le16(0)
    out += le16(total)
    out += le16(total)
    out += le32(directory.count)
    out += le32(start)
    out += le16(0)
    return Data(out)
}

func run() -> Int32 {
    var failures: Int32 = 0
    func check(_ ok: Bool, _ name: String) {
        if !ok { print("FAIL \(name)"); failures += 1 }
    }
    let keep: (String) -> Bool = { ["mp3", "jpg", "lrc"].contains(($0 as NSString).pathExtension.lowercased()) }
    func entries(_ data: Data) -> [ZIPDirectory.Entry]? { try? ZIPDirectory.entries(in: data, keeping: keep) }

    let song = Array("stored song bytes".utf8)
    let cover = [UInt8](repeating: 7, count: 40)
    let plain = archive([
        Local(name: "good.mp3", method: 0, body: song, size: song.count),
        Local(name: "cover.jpg", method: 0, body: cover, size: cover.count),
        Local(name: "notes.pdf", method: 0, body: song, size: song.count),
    ]) { at in [
        Central(name: "Disc 1/good.mp3", method: 0, compressed: song.count, size: song.count, offset: at[0]),
        Central(name: "cover.jpg", method: 0, compressed: cover.count, size: cover.count, offset: at[1]),
        Central(name: "notes.pdf", method: 0, compressed: song.count, size: song.count, offset: at[2]),
    ] }
    let read = entries(plain)
    check(read?.map(\.path) == ["Disc 1/good.mp3", "cover.jpg"], "a normal archive lists its songs and art: \(String(describing: read?.map(\.path)))")
    check(read?.first?.size == song.count && read?.first?.data.count == song.count, "a stored song keeps its size")

    let body = [UInt8](repeating: 0, count: 16)
    let sameBody = archive([Local(name: "a.mp3", method: 0, body: body, size: body.count)]) { at in
        (1...50).map { Central(name: "t/\($0).mp3", method: 0, compressed: body.count, size: body.count, offset: at[0]) }
    }
    let many = entries(sameBody)
    check(many == nil, "50 names pointing at one stored body are refused, got \(many?.count ?? 0) entries")

    let inner = Local(name: "b.mp3", method: 0, body: body, size: body.count)
    let outerBody = [UInt8](repeating: 1, count: 10) + localHeader(inner) + [UInt8](repeating: 2, count: 10)
    let nested = archive([Local(name: "a.mp3", method: 0, body: outerBody, size: outerBody.count)]) { at in [
        Central(name: "a.mp3", method: 0, compressed: outerBody.count, size: outerBody.count, offset: at[0]),
        Central(name: "b.mp3", method: 0, compressed: body.count, size: body.count, offset: at[0] + 30 + 5 + 10),
    ] }
    check(entries(nested) == nil, "an entry whose data sits inside another entry's data is refused")

    let mismatch = archive([Local(name: "a.mp3", method: 0, body: body, size: 1_000_000)]) { at in [
        Central(name: "a.mp3", method: 0, compressed: body.count, size: 1_000_000, offset: at[0]),
    ] }
    check(entries(mismatch) == nil, "a stored entry whose two sizes differ is refused")

    let tiny = [UInt8](repeating: 3, count: 10)
    let bomb = archive([Local(name: "a.mp3", method: 8, body: tiny, size: 20_000_000)]) { at in [
        Central(name: "a.mp3", method: 8, compressed: tiny.count, size: 20_000_000, offset: at[0]),
    ] }
    check(entries(bomb) == nil, "10 bytes that claim to unpack to 20 MB are refused")

    let small = archive([Local(name: "a.lrc", method: 8, body: tiny, size: 5_000)]) { at in [
        Central(name: "a.lrc", method: 8, compressed: tiny.count, size: 5_000, offset: at[0]),
    ] }
    check(entries(small)?.count == 1, "a small file that packs down well still imports")

    let crowd = archive([Local(name: "a.mp3", method: 0, body: body, size: body.count)], declared: 60_000) { at in [
        Central(name: "a.mp3", method: 0, compressed: body.count, size: body.count, offset: at[0]),
    ] }
    check(entries(crowd) == nil, "an archive that says it holds 60,000 entries is refused")

    if failures == 0 { print("zip-limits: ok") }
    return failures == 0 ? 0 : 1
}

exit(run())
