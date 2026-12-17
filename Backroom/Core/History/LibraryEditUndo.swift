import Foundation

enum LibraryEditUndo {
    enum Kind: Equatable, Sendable {
        case tags(songs: Int)
        case reset(songs: Int)
        case cover
        case merge(albums: Int, title: String)
    }

    static func reverting<Value: Equatable>(_ edits: [String: Value?], before: (String) -> Value??) -> [String: Value?] {
        var revert: [String: Value?] = [:]
        for (id, new) in edits {
            guard let old = before(id), old != new else { continue }
            revert[id] = .some(old)
        }
        return revert
    }

    static func kind<Value>(of edits: [String: Value?], reverting revert: [String: Value?]) -> Kind? {
        guard !revert.isEmpty else { return nil }
        let cleared = revert.keys.allSatisfy { edits[$0].map { $0 == nil } ?? false }
        return cleared ? .reset(songs: revert.count) : .tags(songs: revert.count)
    }

    static func isCover(_ kind: Kind, songs: Set<String>, album: Set<String>) -> Bool {
        guard case .tags = kind, !songs.isEmpty else { return false }
        return songs.isSubset(of: album)
    }
}
