import Foundation

enum AlbumLookup {
    static func resolve(_ id: String, isPresent: (String) -> Bool, renamed: [String: String]) -> String {
        var id = id
        var seen: Set<String> = [id]
        while !isPresent(id), let next = renamed[id], seen.insert(next).inserted {
            id = next
        }
        return id
    }

    static func renames(_ previous: [String: String], gone: [String: [String]], owner: [String: String],
                        present: some Sequence<String>) -> [String: String] {
        var next = previous
        for (oldID, songIDs) in gone {
            if let target = songIDs.lazy.compactMap({ owner[$0] }).first {
                next[oldID] = target
            }
        }
        for id in present { next[id] = nil }
        return next
    }

    static func page<Album>(_ id: String, renamed: [String: String], last: Album,
                            find: (String) -> Album?) -> (id: String, album: Album) {
        let current = resolve(id, isPresent: { find($0) != nil }, renamed: renamed)
        return (current, find(current) ?? last)
    }
}
