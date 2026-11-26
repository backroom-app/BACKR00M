import Foundation

enum FLACMetadata {
    struct Block {
        let type: UInt8
        let isLast: Bool
        let body: Range<Int>
    }

    static func id3v2Length<Bytes: RandomAccessCollection<UInt8>>(_ bytes: Bytes) -> Int where Bytes.Index == Int {
        let s = bytes.startIndex
        guard bytes.count >= 10, bytes[s] == 0x49, bytes[s + 1] == 0x44, bytes[s + 2] == 0x33 else { return 0 }
        let size = (6...9).reduce(0) { $0 << 7 | Int(bytes[s + $1] & 0x7F) }
        let footer = bytes[s + 5] & 0x10 != 0 ? 10 : 0
        return min(bytes.count, 10 + size + footer)
    }

    static func blocks<Bytes: RandomAccessCollection<UInt8>>(_ bytes: Bytes) -> (blocks: [Block], audioStart: Int)?
        where Bytes.Index == Int {
        let s = bytes.startIndex
        let prefix = id3v2Length(bytes)
        guard bytes.count > prefix + 42,
              Array(bytes[(s + prefix)..<(s + prefix + 4)]) == Array("fLaC".utf8) else { return nil }
        var blocks: [Block] = []
        var offset = prefix + 4
        while true {
            guard offset + 4 <= bytes.count else { return nil }
            let head = bytes[s + offset]
            let length = Int(bytes[s + offset + 1]) << 16 | Int(bytes[s + offset + 2]) << 8 | Int(bytes[s + offset + 3])
            guard offset + 4 + length <= bytes.count else { return nil }
            blocks.append(Block(type: head & 0x7F, isLast: head & 0x80 != 0, body: (offset + 4)..<(offset + 4 + length)))
            offset += 4 + length
            if head & 0x80 != 0 { return (blocks, offset) }
        }
    }

    static func bitsPerSample(_ data: Data) -> Int? {
        let bytes = data.startIndex == 0 ? data : Data(data)
        guard let info = blocks(bytes)?.blocks.first, info.type == 0, info.body.count == 34 else { return nil }
        let at = info.body.lowerBound
        return (Int(bytes[at + 12] & 0x01) << 4 | Int(bytes[at + 13] >> 4)) + 1
    }
}

struct FLACTags {
    private(set) var fields: [String: String] = [:]
    private(set) var picture: Data?

    subscript(_ names: String...) -> String? {
        names.lazy.compactMap { fields[$0] }.first
    }

    static func read(_ url: URL) -> FLACTags? {
        guard let data = try? Data(contentsOf: url, options: .alwaysMapped) else { return nil }
        return parse(data)
    }

    static func parse(_ data: Data) -> FLACTags? {
        let bytes = data.startIndex == 0 ? data : Data(data)
        guard let header = FLACMetadata.blocks(bytes) else { return nil }
        var tags = FLACTags()
        var frontCover = false
        for block in header.blocks {
            let body = bytes[block.body]
            switch block.type {
            case 4: tags.readComments(body)
            case 6:
                guard !frontCover, let found = Self.picture(body) else { continue }
                if tags.picture == nil || found.type == 3 { tags.picture = found.image }
                frontCover = found.type == 3
            default: break
            }
        }
        return tags
    }

    private static func le32(_ bytes: Data, _ at: Int) -> Int? {
        guard at + 4 <= bytes.endIndex else { return nil }
        return Int(bytes[at]) | Int(bytes[at + 1]) << 8 | Int(bytes[at + 2]) << 16 | Int(bytes[at + 3]) << 24
    }

    private static func be32(_ bytes: Data, _ at: Int) -> Int? {
        guard at + 4 <= bytes.endIndex else { return nil }
        return Int(bytes[at]) << 24 | Int(bytes[at + 1]) << 16 | Int(bytes[at + 2]) << 8 | Int(bytes[at + 3])
    }

    private mutating func readComments(_ body: Data) {
        var at = body.startIndex
        guard let vendor = Self.le32(body, at) else { return }
        at += 4 + vendor
        guard let count = Self.le32(body, at) else { return }
        at += 4
        for _ in 0..<count {
            guard let length = Self.le32(body, at), at + 4 + length <= body.endIndex else { return }
            let text = String(decoding: body[(at + 4)..<(at + 4 + length)], as: UTF8.self)
            at += 4 + length
            guard let equals = text.firstIndex(of: "=") else { continue }
            let key = text[..<equals].uppercased()
            let value = text[text.index(after: equals)...].trimmingCharacters(in: .whitespacesAndNewlines)
            if fields[key] == nil, !value.isEmpty { fields[key] = value }
        }
    }

    private static func picture(_ body: Data) -> (type: Int, image: Data)? {
        var at = body.startIndex
        guard let type = be32(body, at), let mime = be32(body, at + 4) else { return nil }
        at += 8 + mime
        guard let description = be32(body, at) else { return nil }
        at += 4 + description + 16
        guard let length = be32(body, at), at + 4 + length <= body.endIndex, length > 0 else { return nil }
        return (type, Data(body[(at + 4)..<(at + 4 + length)]))
    }
}
