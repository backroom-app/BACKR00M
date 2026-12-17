import Foundation

enum ScanDiff {
    struct Row: Equatable, Sendable {
        let fileBacked: Bool
        let version: Int?
        let modified: TimeInterval
    }

    struct Plan: Equatable, Sendable {
        let toParse: [String]
        let removed: [String]
    }

    static func plan(files: [String], modified: [String: TimeInterval], rows: [String: Row],
                     version: Int, key: (String) -> String) -> Plan {
        let found = Set(files.map(key))
        let removed = rows
            .filter { rowKey, row in row.fileBacked && rowKey.hasPrefix("/") && !found.contains(rowKey) }
            .keys
            .sorted()
        let toParse = files.filter { file in
            guard let row = rows[key(file)] else { return true }
            return !(row.version == version && row.modified == (modified[file] ?? 0))
        }
        return Plan(toParse: toParse, removed: removed)
    }

    static func applying<Entry>(removed: [String], upserted: [String: Entry], to fresh: [String: Entry],
                                fileExists: (String) -> Bool) -> [String: Entry] {
        var out = fresh
        for path in removed where !fileExists(path) { out.removeValue(forKey: path) }
        for (path, entry) in upserted {
            let alive = path.hasPrefix("/") ? fileExists(path) : fresh[path] != nil
            if alive { out[path] = entry }
        }
        return out
    }
}
