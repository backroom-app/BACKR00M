import Foundation

enum FLACFixture {
    static func crc8(_ bytes: [UInt8]) -> UInt8 {
        var crc: UInt8 = 0
        for byte in bytes {
            crc ^= byte
            for _ in 0..<8 { crc = crc & 0x80 != 0 ? (crc << 1) ^ 0x07 : crc << 1 }
        }
        return crc
    }

    static func crc16(_ bytes: [UInt8]) -> UInt16 {
        var crc: UInt16 = 0
        for byte in bytes {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 != 0 ? (crc << 1) ^ 0x8005 : crc << 1 }
        }
        return crc
    }

    private static func utf8Number(_ n: Int) -> [UInt8] {
        if n < 0x80 { return [UInt8(n)] }
        if n < 0x800 { return [0xC0 | UInt8(n >> 6), 0x80 | UInt8(n & 0x3F)] }
        return [0xE0 | UInt8(n >> 12), 0x80 | UInt8((n >> 6) & 0x3F), 0x80 | UInt8(n & 0x3F)]
    }

    private static func frame(number: Int, value: Int16) -> [UInt8] {
        var frame: [UInt8] = [0xFF, 0xF8, 0xC9, 0x08]
        frame += utf8Number(number)
        frame.append(crc8(frame))
        frame += [0x00, UInt8(UInt16(bitPattern: value) >> 8), UInt8(UInt16(bitPattern: value) & 0xFF)]
        let crc = crc16(frame)
        return frame + [UInt8(crc >> 8), UInt8(crc & 0xFF)]
    }

    static func file(silentFrames: Int, loudFrames: Int, comments: [String]) -> Data {
        let total = UInt64((silentFrames + loudFrames) * 4096)
        var info: [UInt8] = [0x10, 0x00, 0x10, 0x00, 0, 0, 0, 0, 0, 0]
        let packed = UInt64(44_100) << 44 | 15 << 36 | total
        for shift in stride(from: 56, through: 0, by: -8) { info.append(UInt8((packed >> UInt64(shift)) & 0xFF)) }
        info += [UInt8](repeating: 0, count: 16)
        var bytes = Array("fLaC".utf8) + [0x00, 0x00, 0x00, 34] + info
        var block: [UInt8] = []
        func le32(_ v: Int) { block += [UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF), UInt8((v >> 16) & 0xFF), UInt8(v >> 24)] }
        let vendor = Array("test".utf8)
        le32(vendor.count)
        block += vendor
        le32(comments.count)
        for comment in comments {
            let text = Array(comment.utf8)
            le32(text.count)
            block += text
        }
        bytes += [0x84, UInt8(block.count >> 16), UInt8((block.count >> 8) & 0xFF), UInt8(block.count & 0xFF)] + block
        for n in 0..<(silentFrames + loudFrames) { bytes += frame(number: n, value: n < silentFrames ? 0 : 8000) }
        return Data(bytes)
    }
}
