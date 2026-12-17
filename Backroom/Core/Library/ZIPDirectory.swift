import Foundation

enum ZIPDirectory {
    struct Entry: Equatable, Sendable {
        let path: String
        let method: UInt16
        let data: Range<Int>
        let size: Int
    }

    struct Unreadable: Error {}

    static let storedMethod: UInt16 = 0
    static let deflateMethod: UInt16 = 8
    static let maxEntries = 10_000
    static let maxEntrySize = 250_000_000
    static let maxRatio = 100
    static let ratioFreeSize = 10_000_000
    private static let endRecordSignature: UInt32 = 0x06054b50
    private static let centralHeaderSignature: UInt32 = 0x02014b50
    private static let localHeaderSignature: UInt32 = 0x04034b50
    private static let endRecordSearchWindow = 65_557

    static func entries(in data: Data, keeping wanted: (String) -> Bool) throws -> [Entry] {
        let count = data.count
        guard count >= 22 else { throw Unreadable() }

        func u16(_ offset: Int) -> UInt16 {
            guard offset + 2 <= count else { return 0 }
            return UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
        }
        func u32(_ offset: Int) -> UInt32 {
            guard offset + 4 <= count else { return 0 }
            return UInt32(data[offset])
                | (UInt32(data[offset + 1]) << 8)
                | (UInt32(data[offset + 2]) << 16)
                | (UInt32(data[offset + 3]) << 24)
        }

        var eocdOffset = -1
        let minSearch = max(0, count - endRecordSearchWindow)
        for idx in stride(from: count - 22, through: minSearch, by: -1) {
            if u32(idx) == endRecordSignature {
                eocdOffset = idx
                break
            }
        }
        guard eocdOffset >= 0 else { throw Unreadable() }

        let totalEntries = Int(u16(eocdOffset + 10))
        guard totalEntries <= maxEntries else { throw Unreadable() }
        var cursor = Int(u32(eocdOffset + 16))
        var entries: [Entry] = []
        var spans: [Range<Int>] = []

        for _ in 0..<totalEntries {
            guard cursor + 46 <= count, u32(cursor) == centralHeaderSignature else { break }
            let method = u16(cursor + 10)
            let compressedSize = Int(u32(cursor + 20))
            let uncompressedSize = Int(u32(cursor + 24))
            let nameLen = Int(u16(cursor + 28))
            let extraLen = Int(u16(cursor + 30))
            let commentLen = Int(u16(cursor + 32))
            let localHeaderOffset = Int(u32(cursor + 42))

            let nameStart = cursor + 46
            guard nameStart + nameLen <= count else { break }
            let rawName = String(decoding: data[nameStart..<(nameStart + nameLen)], as: UTF8.self)
            cursor = nameStart + nameLen + extraLen + commentLen

            if rawName.hasSuffix("/") || rawName.contains("__MACOSX/") || rawName.hasPrefix(".") {
                continue
            }
            let path = rawName
                .split(separator: "/")
                .filter { $0 != ".." && $0 != "." && !$0.hasPrefix(".") }
                .joined(separator: "/")
            guard !path.isEmpty, wanted(path) else { continue }

            guard localHeaderOffset + 30 <= count, u32(localHeaderOffset) == localHeaderSignature else { continue }
            let localNameLen = Int(u16(localHeaderOffset + 26))
            let localExtraLen = Int(u16(localHeaderOffset + 28))
            let dataStart = localHeaderOffset + 30 + localNameLen + localExtraLen
            guard dataStart + compressedSize <= count else { continue }

            switch method {
            case storedMethod:
                guard compressedSize == uncompressedSize else { throw Unreadable() }
            case deflateMethod:
                guard uncompressedSize > 0, uncompressedSize <= maxEntrySize else { continue }
                guard uncompressedSize <= max(compressedSize * maxRatio, ratioFreeSize) else { throw Unreadable() }
            default:
                continue
            }
            spans.append(localHeaderOffset..<(dataStart + compressedSize))
            entries.append(Entry(path: path, method: method,
                                 data: dataStart..<(dataStart + compressedSize), size: uncompressedSize))
        }
        let ordered = spans.sorted { $0.lowerBound < $1.lowerBound }
        for (earlier, later) in zip(ordered, ordered.dropFirst()) where later.lowerBound < earlier.upperBound {
            throw Unreadable()
        }
        return entries
    }
}
