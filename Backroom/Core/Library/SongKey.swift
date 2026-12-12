import Foundation

enum SongKey {
    static func canonicalPath(_ key: String) -> String {
        guard key.hasPrefix("/") else { return key }
        if let r = key.range(of: "/Containers/Data/Application/") {
            let tail = key[r.upperBound...]
            if let slash = tail.firstIndex(of: "/") { return String(tail[tail.index(after: slash)...]) }
        }
        if key.hasPrefix("/var/") { return "/private" + key }
        return key
    }

    static func stable(_ id: String) -> String {
        let prefix = "local."
        guard id.hasPrefix(prefix) else { return id }
        return prefix + canonicalPath(String(id.dropFirst(prefix.count)))
    }

    static func overrideKey(songID id: String) -> String {
        let local = "local."
        return id.hasPrefix(local) ? canonicalPath(String(id.dropFirst(local.count))) : id
    }
}
