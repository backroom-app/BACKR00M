import Foundation

enum ImportCapture {
    static let largestFile = 20_000_000
    private static let fileExtensions: Set<String> = ["csv", "tsv", "json", "zip", "txt"]
    private static let mimeTypes: Set<String> = [
        "text/csv", "application/csv", "text/tab-separated-values", "application/json",
        "application/zip", "application/x-zip-compressed", "text/plain",
    ]

    static func accepts(mimeType: String?, fileName: String?) -> Bool {
        if let fileName, case let ext = (fileName as NSString).pathExtension.lowercased(), !ext.isEmpty {
            return fileExtensions.contains(ext)
        }
        guard let mimeType else { return false }
        let base = mimeType.split(separator: ";").first.map { $0.trimmingCharacters(in: .whitespaces).lowercased() } ?? ""
        return mimeTypes.contains(base)
    }

    static func lists(_ data: Data, fileName: String) -> [ImportedList] {
        guard data.count <= largestFile else { return [] }
        guard (fileName as NSString).pathExtension.lowercased() == "zip" else {
            return LibraryImportFile.lists(data, fileName: fileName)
        }
        return storedEntries(data).flatMap { LibraryImportFile.lists($0.data, fileName: $0.name) }
    }

    static func storedEntries(_ data: Data) -> [(name: String, data: Data)] {
        let bytes = [UInt8](data)
        func u16(_ at: Int) -> Int { at + 2 <= bytes.count ? Int(bytes[at]) | Int(bytes[at + 1]) << 8 : -1 }
        func u32(_ at: Int) -> Int { at + 4 <= bytes.count ? u16(at) | u16(at + 2) << 16 : -1 }
        guard bytes.count >= 22 else { return [] }
        var end = bytes.count - 22
        while end >= 0, u32(end) != 0x06054b50 { end -= 1 }
        guard end >= 0 else { return [] }
        let count = u16(end + 10)
        var at = u32(end + 16)
        var found: [(name: String, data: Data)] = []
        for _ in 0..<max(count, 0) {
            guard at >= 0, u32(at) == 0x02014b50 else { break }
            let method = u16(at + 10), size = u32(at + 24), nameLength = u16(at + 28)
            let extra = u16(at + 30), comment = u16(at + 32), local = u32(at + 42)
            guard size >= 0, nameLength >= 0, extra >= 0, comment >= 0, at + 46 + nameLength <= bytes.count else { break }
            let path = String(decoding: bytes[(at + 46)..<(at + 46 + nameLength)], as: UTF8.self)
            at += 46 + nameLength + extra + comment
            let name = (path as NSString).lastPathComponent
            guard method == 0, !path.hasSuffix("/"), !path.hasPrefix("__MACOSX/"), !name.hasPrefix("._"),
                  ["csv", "tsv", "json"].contains((name as NSString).pathExtension.lowercased()),
                  local >= 0, u32(local) == 0x04034b50 else { continue }
            let start = local + 30 + u16(local + 26) + u16(local + 28)
            guard start >= 0, start + size <= bytes.count else { continue }
            found.append((name, Data(bytes[start..<(start + size)])))
        }
        return found
    }
}
