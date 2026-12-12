import Foundation

enum SongKey {
    static func canonicalPath(_ key: String) -> String {
        guard key.hasPrefix("/") else { return key }
        if let r = key.range(of: "/Containers/Data/Application/") {
            let tail = key[r.upperBound...]
            if let slash = tail.firstIndex(of: "/") { return String(tail[tail.index(after: slash)...]) }
        }
        return filePath(key)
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

    static func filePath(_ path: String) -> String {
        path.hasPrefix("/var/") ? "/private" + path : path
    }

    static func localID(path: String) -> String {
        "local." + filePath(path)
    }

    static func rowKey(path: String) -> String {
        filePath(path)
    }

    struct Place: Equatable, Sendable {
        let path: String
        let id: String
    }

    static func rebased(path: String, id: String, documents: String) -> Place? {
        guard let app = path.range(of: "/Containers/Data/Application/"),
              let docs = path.range(of: "/Documents/", range: app.upperBound..<path.endIndex)
        else { return nil }
        let live = filePath(documents) + "/" + path[docs.upperBound...]
        let liveID = stable(id) == stable("local." + path) ? localID(path: live) : id
        guard live != path || liveID != id else { return nil }
        return Place(path: live, id: liveID)
    }
}
