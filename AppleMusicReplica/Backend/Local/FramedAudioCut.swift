import Foundation

enum FramedAudioCut {
    struct Unreadable: LocalizedError {
        let why: String
        var errorDescription: String? { "Trim failed (\(why))" }
    }

    private struct Frame {
        let range: Range<Int>
        let samples: Int
    }

    static func cut(_ data: Data, ext: String, keepFrom start: Double, to end: Double) throws -> Data {
        let bytes = [UInt8](data)
        switch ext {
        case "flac": return Data(try cutFLAC(bytes, from: start, to: end))
        case "mp3", "aac": return Data(try cutMPEG(bytes, from: start, to: end))
        default: throw Unreadable(why: ".\(ext) is not a framed format")
        }
    }

    private static func kept(_ frames: [Frame], rate: Int, from start: Double, to end: Double) -> Range<Int> {
        let startSample = Int(start * Double(rate))
        let endSample = Int((end * Double(rate)).rounded(.up))
        var position = 0
        var first = 0
        var last = frames.count - 1
        for (index, frame) in frames.enumerated() {
            if position <= startSample { first = index }
            if position + frame.samples >= endSample { last = index; break }
            position += frame.samples
        }
        return first..<max(first, last) + 1
    }

    private static func id3v2Length(_ bytes: [UInt8]) -> Int {
        guard bytes.count >= 10, bytes[0] == 0x49, bytes[1] == 0x44, bytes[2] == 0x33 else { return 0 }
        let size = bytes[6...9].reduce(0) { $0 << 7 | Int($1 & 0x7F) }
        let footer = bytes[5] & 0x10 != 0 ? 10 : 0
        return min(bytes.count, 10 + size + footer)
    }

    static func crc8(_ bytes: ArraySlice<UInt8>) -> UInt8 {
        var crc: UInt8 = 0
        for byte in bytes {
            crc ^= byte
            for _ in 0..<8 { crc = crc & 0x80 != 0 ? (crc << 1) ^ 0x07 : crc << 1 }
        }
        return crc
    }

    static func crc16(_ bytes: ArraySlice<UInt8>) -> UInt16 {
        var crc: UInt16 = 0
        for byte in bytes {
            crc ^= UInt16(byte) << 8
            for _ in 0..<8 { crc = crc & 0x8000 != 0 ? (crc << 1) ^ 0x8005 : crc << 1 }
        }
        return crc
    }

    private struct FLACHeader {
        let length: Int
        let numberRange: Range<Int>
        let samples: Int
        let variable: Bool
    }

    private static func flacBlockSize(code: UInt8, bytes: [UInt8], at offset: Int) -> (samples: Int, extra: Int)? {
        switch code {
        case 1: return (192, 0)
        case 2...5: return (576 << Int(code - 2), 0)
        case 6: return offset < bytes.count ? (Int(bytes[offset]) + 1, 1) : nil
        case 7: return offset + 1 < bytes.count ? ((Int(bytes[offset]) << 8 | Int(bytes[offset + 1])) + 1, 2) : nil
        case 8...15: return (256 << Int(code - 8), 0)
        default: return nil
        }
    }

    private static func flacHeader(_ bytes: [UInt8], at start: Int) -> FLACHeader? {
        guard start + 5 < bytes.count, bytes[start] == 0xFF, bytes[start + 1] & 0xFE == 0xF8,
              bytes[start + 3] & 0x01 == 0 else { return nil }
        let first = bytes[start + 4]
        var count = 1
        if first & 0x80 != 0 {
            count = (~first).leadingZeroBitCount
            guard (2...7).contains(count) else { return nil }
        }
        var offset = start + 4 + count
        guard offset <= bytes.count else { return nil }
        guard let block = flacBlockSize(code: bytes[start + 2] >> 4, bytes: bytes, at: offset) else { return nil }
        offset += block.extra
        switch bytes[start + 2] & 0x0F {
        case 12: offset += 1
        case 13, 14: offset += 2
        case 15: return nil
        default: break
        }
        guard offset < bytes.count, crc8(bytes[start..<offset]) == bytes[offset] else { return nil }
        return FLACHeader(length: offset + 1 - start, numberRange: (start + 4)..<(start + 4 + count),
                          samples: block.samples, variable: bytes[start + 1] & 0x01 == 1)
    }

    private static func utf8Number(_ value: Int) -> [UInt8] {
        if value < 0x80 { return [UInt8(value)] }
        let limits = [0x800, 0x10000, 0x20_0000, 0x400_0000, 0x8000_0000]
        let count = (limits.firstIndex { value < $0 } ?? 5) + 2
        var tail: [UInt8] = []
        var rest = value
        for _ in 1..<count {
            tail.insert(0x80 | UInt8(rest & 0x3F), at: 0)
            rest >>= 6
        }
        let lead: UInt8 = count == 7 ? 0xFE : UInt8(truncatingIfNeeded: 0xFF << (8 - count)) | UInt8(rest)
        return [lead] + tail
    }

    private static func cutFLAC(_ bytes: [UInt8], from start: Double, to end: Double) throws -> [UInt8] {
        let prefix = id3v2Length(bytes)
        guard bytes.count > prefix + 42, Array(bytes[prefix..<(prefix + 4)]) == Array("fLaC".utf8) else {
            throw Unreadable(why: "not a FLAC file")
        }
        var blocks: [(type: UInt8, last: Bool, body: [UInt8])] = []
        var offset = prefix + 4
        while true {
            guard offset + 4 <= bytes.count else { throw Unreadable(why: "FLAC header cut short") }
            let head = bytes[offset]
            let length = Int(bytes[offset + 1]) << 16 | Int(bytes[offset + 2]) << 8 | Int(bytes[offset + 3])
            guard offset + 4 + length <= bytes.count else { throw Unreadable(why: "FLAC header cut short") }
            blocks.append((head & 0x7F, head & 0x80 != 0, Array(bytes[(offset + 4)..<(offset + 4 + length)])))
            offset += 4 + length
            if head & 0x80 != 0 { break }
        }
        guard let info = blocks.first, info.type == 0, info.body.count == 34 else {
            throw Unreadable(why: "FLAC stream info missing")
        }
        let rate = Int(info.body[10]) << 12 | Int(info.body[11]) << 4 | Int(info.body[12] >> 4)
        guard rate > 0 else { throw Unreadable(why: "FLAC sample rate missing") }

        var frames: [Frame] = []
        var headers: [FLACHeader] = []
        var cursor = offset
        guard let firstHeader = flacHeader(bytes, at: cursor) else { throw Unreadable(why: "no FLAC frames") }
        var header = firstHeader
        while cursor < bytes.count {
            var next = cursor + header.length + 2
            var nextHeader: FLACHeader?
            while next + 1 < bytes.count {
                if bytes[next] == 0xFF, bytes[next + 1] & 0xFE == 0xF8, let found = flacHeader(bytes, at: next) {
                    let crc = crc16(bytes[cursor..<(next - 2)])
                    if UInt16(bytes[next - 2]) << 8 | UInt16(bytes[next - 1]) == crc {
                        nextHeader = found
                        break
                    }
                }
                next += 1
            }
            if nextHeader == nil { next = bytes.count }
            frames.append(Frame(range: cursor..<next, samples: header.samples))
            headers.append(header)
            guard let following = nextHeader else { break }
            header = following
            cursor = next
        }

        let keep = kept(frames, rate: rate, from: start, to: end)
        var out = Array(bytes[..<prefix]) + Array("fLaC".utf8)
        var total = 0
        var body: [UInt8] = []
        for (number, index) in keep.enumerated() {
            let frame = frames[index]
            let head = headers[index]
            let lead = frame.range.lowerBound
            let renumbered = head.variable ? total : number
            var rebuilt = Array(bytes[lead..<head.numberRange.lowerBound]) + utf8Number(renumbered)
            rebuilt += bytes[head.numberRange.upperBound..<(lead + head.length - 1)]
            rebuilt.append(crc8(rebuilt[...]))
            rebuilt += bytes[(lead + head.length)..<(frame.range.upperBound - 2)]
            let crc = crc16(rebuilt[...])
            rebuilt += [UInt8(crc >> 8), UInt8(crc & 0xFF)]
            body += rebuilt
            total += frame.samples
        }
        for (index, block) in blocks.enumerated() {
            var content = block.body
            var type = block.type
            if index == 0 {
                let packed = UInt64(content[13] & 0xF0) << 32 | UInt64(total)
                content[13] = UInt8((packed >> 32) & 0xFF)
                content[14] = UInt8((packed >> 24) & 0xFF)
                content[15] = UInt8((packed >> 16) & 0xFF)
                content[16] = UInt8((packed >> 8) & 0xFF)
                content[17] = UInt8(packed & 0xFF)
                for i in 4..<10 { content[i] = 0 }
                for i in 18..<34 { content[i] = 0 }
            } else if type == 3 {
                type = 1
                content = [UInt8](repeating: 0, count: content.count)
            }
            out.append((block.last ? 0x80 : 0) | type)
            out += [UInt8((content.count >> 16) & 0xFF), UInt8((content.count >> 8) & 0xFF), UInt8(content.count & 0xFF)]
            out += content
        }
        return out + body
    }

    private static let mpeg1Rates = [44_100, 48_000, 32_000]
    private static let mpeg1Layer3 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320]
    private static let mpeg1Layer2 = [0, 32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384]
    private static let mpeg1Layer1 = [0, 32, 64, 96, 128, 160, 192, 224, 256, 288, 320, 352, 384, 416, 448]
    private static let mpeg2Layer1 = [0, 32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256]
    private static let mpeg2Layer23 = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160]
    private static let adtsRates = [96_000, 88_200, 64_000, 48_000, 44_100, 32_000, 24_000, 22_050, 16_000, 12_000, 11_025, 8_000, 7_350]

    private struct MPEGFrame {
        let length: Int
        let samples: Int
        let rate: Int
        let sideInfoEnd: Int
    }

    private static func mpegFrame(_ bytes: [UInt8], at i: Int) -> MPEGFrame? {
        guard i + 7 <= bytes.count, bytes[i] == 0xFF, bytes[i + 1] & 0xE0 == 0xE0 else { return nil }
        let layerBits = (bytes[i + 1] >> 1) & 0x03
        if layerBits == 0 {
            guard bytes[i + 1] & 0xF0 == 0xF0 else { return nil }
            let rateIndex = Int((bytes[i + 2] >> 2) & 0x0F)
            guard rateIndex < adtsRates.count else { return nil }
            let length = Int(bytes[i + 3] & 0x03) << 11 | Int(bytes[i + 4]) << 3 | Int(bytes[i + 5] >> 5)
            guard length >= 7 else { return nil }
            return MPEGFrame(length: length, samples: 1024 * (Int(bytes[i + 6] & 0x03) + 1), rate: adtsRates[rateIndex],
                             sideInfoEnd: i)
        }
        let version = (bytes[i + 1] >> 3) & 0x03
        guard version != 1 else { return nil }
        let bitrateIndex = Int(bytes[i + 2] >> 4)
        let rateIndex = Int((bytes[i + 2] >> 2) & 0x03)
        guard bitrateIndex != 0, bitrateIndex != 15, rateIndex != 3 else { return nil }
        let isMPEG1 = version == 3
        let rate = mpeg1Rates[rateIndex] >> (isMPEG1 ? 0 : version == 2 ? 1 : 2)
        let padding = Int((bytes[i + 2] >> 1) & 0x01)
        let layer = 4 - Int(layerBits)
        let table = isMPEG1 ? [mpeg1Layer1, mpeg1Layer2, mpeg1Layer3][layer - 1] : layer == 1 ? mpeg2Layer1 : mpeg2Layer23
        let bitrate = table[bitrateIndex] * 1000
        let length: Int
        let samples: Int
        switch layer {
        case 1:
            length = (12 * bitrate / rate + padding) * 4
            samples = 384
        case 2:
            length = 144 * bitrate / rate + padding
            samples = 1152
        default:
            length = (isMPEG1 ? 144 : 72) * bitrate / rate + padding
            samples = isMPEG1 ? 1152 : 576
        }
        let mono = bytes[i + 3] >> 6 == 3
        let side = isMPEG1 ? (mono ? 17 : 32) : (mono ? 9 : 17)
        let crc = bytes[i + 1] & 0x01 == 0 ? 2 : 0
        return length > 4 ? MPEGFrame(length: length, samples: samples, rate: rate, sideInfoEnd: i + 4 + crc + side) : nil
    }

    private static func readBE32(_ bytes: [UInt8], _ at: Int) -> Int {
        Int(bytes[at]) << 24 | Int(bytes[at + 1]) << 16 | Int(bytes[at + 2]) << 8 | Int(bytes[at + 3])
    }

    private static func writeBE32(_ value: Int, into bytes: inout [UInt8], at: Int) {
        for k in 0..<4 { bytes[at + k] = UInt8((value >> (24 - 8 * k)) & 0xFF) }
    }

    private static func cutMPEG(_ bytes: [UInt8], from start: Double, to end: Double) throws -> [UInt8] {
        let prefix = id3v2Length(bytes)
        var suffixStart = bytes.count
        if bytes.count >= prefix + 128, Array(bytes[(bytes.count - 128)..<(bytes.count - 125)]) == Array("TAG".utf8) {
            suffixStart = bytes.count - 128
        }
        var frames: [Frame] = []
        var info: (frame: Range<Int>, tag: Int)?
        var rate = 0
        var cursor = prefix
        while cursor < suffixStart {
            guard let frame = mpegFrame(bytes, at: cursor), cursor + frame.length <= suffixStart else {
                if frames.isEmpty { cursor += 1; continue }
                break
            }
            if frames.isEmpty, rate == 0, info == nil, frame.sideInfoEnd + 4 <= cursor + frame.length {
                let tag = String(decoding: bytes[frame.sideInfoEnd..<(frame.sideInfoEnd + 4)], as: UTF8.self)
                if tag == "Xing" || tag == "Info" {
                    info = (cursor..<(cursor + frame.length), frame.sideInfoEnd - cursor)
                    rate = frame.rate
                    cursor += frame.length
                    continue
                }
            }
            rate = frame.rate
            frames.append(Frame(range: cursor..<(cursor + frame.length), samples: frame.samples))
            cursor += frame.length
        }
        guard !frames.isEmpty, rate > 0 else { throw Unreadable(why: "no audio frames") }
        let keep = kept(frames, rate: rate, from: start, to: end)
        let audio = keep.flatMap { bytes[frames[$0].range] }
        var out = Array(bytes[..<prefix])
        if let info {
            var tagFrame = Array(bytes[info.frame])
            let at = info.tag
            guard at + 8 <= tagFrame.count else { throw Unreadable(why: "MP3 info frame cut short") }
            let flags = readBE32(tagFrame, at + 4)
            var field = at + 8
            if flags & 1 != 0, field + 4 <= tagFrame.count {
                writeBE32(keep.count, into: &tagFrame, at: field)
                field += 4
            }
            if flags & 2 != 0, field + 4 <= tagFrame.count {
                writeBE32(tagFrame.count + audio.count, into: &tagFrame, at: field)
                field += 4
            }
            if flags & 4 != 0, field + 100 <= tagFrame.count {
                for k in 0..<100 { tagFrame[field + k] = UInt8(k * 256 / 100) }
            }
            out += tagFrame
        }
        return out + audio + bytes[cursor...]
    }
}
