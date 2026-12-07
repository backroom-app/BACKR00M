import Foundation

func streamInfo() -> [UInt8] {
    var body = [UInt8](repeating: 0, count: 34)
    body[10] = 0x0A
    body[11] = 0xC4
    body[12] = 0x40
    return Array("fLaC".utf8) + [0x80, 0x00, 0x00, 0x22] + body
}

func frameHeader(number: UInt8) -> [UInt8] {
    let head: [UInt8] = [0xFF, 0xF8, 0x10, 0x00, number]
    return head + [FramedAudioCut.crc8(head[...])]
}

func frame(number: UInt8) -> [UInt8] {
    let body = frameHeader(number: number) + [0x11, 0x22, 0x33]
    let crc = FramedAudioCut.crc16(body[...])
    return body + [UInt8(crc >> 8), UInt8(crc & 0xFF)]
}

func run() -> Int32 {
    var failures: Int32 = 0
    func check(_ ok: Bool, _ name: String) {
        if !ok { print("FAIL \(name)"); failures += 1 }
    }

    let whole = Data(streamInfo() + frame(number: 0) + frame(number: 1))
    let cut = try? FramedAudioCut.cut(whole, ext: "flac", keepFrom: 0, to: 1)
    check(cut.map { Array($0.prefix(4)) } == Array("fLaC".utf8), "a whole FLAC file still trims")
    check(cut?.count == whole.count, "a trim that keeps every frame keeps every byte, got \(cut?.count ?? -1) of \(whole.count)")

    for tail in [0, 1] {
        let short = Data(streamInfo() + frame(number: 0) + frameHeader(number: 1) + [UInt8](repeating: 0x55, count: tail))
        do {
            _ = try FramedAudioCut.cut(short, ext: "flac", keepFrom: 0, to: 1)
            print("FAIL a FLAC file whose last frame header ends \(tail) byte(s) before the end is refused, not trimmed")
            failures += 1
        } catch is FramedAudioCut.Unreadable {
        } catch {
            print("FAIL a short FLAC frame gives the trim's own error, got \(error)")
            failures += 1
        }
    }

    if failures == 0 { print("flac-cut-short: ok") }
    return failures == 0 ? 0 : 1
}

exit(run())
