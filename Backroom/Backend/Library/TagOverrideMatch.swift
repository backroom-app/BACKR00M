import Foundation

enum TagOverrideMatch {
    static func filename(ofKey key: String) -> String {
        guard let slash = key.lastIndex(of: "/") else { return key }
        return String(key[key.index(after: slash)...])
    }

    static func keysByFilename(_ keys: some Sequence<String>) -> [String: [String]] {
        Dictionary(grouping: keys, by: filename(ofKey:))
    }

    static func lone<Value>(named name: String, in map: [String: Value], byFilename: [String: [String]]?,
                            isMissing: (String) -> Bool) -> Value? {
        var hit: Value?
        var hits = 0
        guard let byFilename else {
            for (key, value) in map where filename(ofKey: key) == name && isMissing(key) {
                hits += 1
                if hits > 1 { return nil }
                hit = value
            }
            return hit
        }
        for key in byFilename[name] ?? [] {
            guard let value = map[key], isMissing(key) else { continue }
            hits += 1
            if hits > 1 { return nil }
            hit = value
        }
        return hit
    }
}
