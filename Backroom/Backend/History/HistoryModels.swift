import Foundation

enum HistorySchema {
    static let version = 1
}

struct PlaylistState: Codable, Equatable, Sendable {
    var name: String
    var items: [String]
}

struct ItemDelta: Codable, Equatable, Sendable {
    struct Insert: Codable, Equatable, Sendable {
        let at: Int
        let id: String
    }

    var removed: [Int]
    var inserted: [Insert]

    var size: Int { removed.count + inserted.count }

    init(removed: [Int], inserted: [Insert]) {
        self.removed = removed
        self.inserted = inserted
    }

    init(from old: [String], to new: [String]) {
        var removed: [Int] = []
        var inserted: [Insert] = []
        for change in new.difference(from: old) {
            switch change {
            case .remove(let offset, _, _): removed.append(offset)
            case .insert(let offset, let id, _): inserted.append(Insert(at: offset, id: id))
            }
        }
        self.removed = removed.sorted(by: >)
        self.inserted = inserted.sorted { $0.at < $1.at }
    }

    func applied(to old: [String]) -> [String]? {
        var list = old
        for offset in removed.sorted(by: >) {
            guard list.indices.contains(offset) else { return nil }
            list.remove(at: offset)
        }
        for insert in inserted.sorted(by: { $0.at < $1.at }) {
            guard insert.at >= 0, insert.at <= list.count else { return nil }
            list.insert(insert.id, at: insert.at)
        }
        return list
    }
}

struct RevisionItems: Codable, Equatable, Sendable {
    var full: [String]?
    var delta: ItemDelta?
}

struct RevisionHeader: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let playlistID: UUID
    let parent: UUID?
    let operation: UUID
    let at: Date
    let chunk: String
    let count: Int
    let name: String?
    let depth: Int
    let contentHash: String
    let sequenceHash: String
    var parentChunk: String?

    var isDeleted: Bool { name == nil }
}

struct OperationSummary: Codable, Equatable, Sendable {
    var playlist: String
    var otherPlaylist: String?
    var oldName: String?
    var added = 0
    var removed = 0
    var moved = 0
    var label: String?
}

struct LibraryOperation: Codable, Identifiable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case baseline, create, delete, rename, add, remove, reorder, edit, move, restore, undo
    }

    let id: UUID
    let kind: Kind
    let at: Date
    let revisions: [UUID]
    let playlists: [UUID]
    var summary: OperationSummary
    var undoes: UUID?
    var undoneKind: Kind?
    var restoredFrom: UUID?
    var schema = HistorySchema.version
}

struct NamedSnapshot: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let playlistID: UUID
    let revision: UUID
    var name: String
    let at: Date
}

struct LibraryIndex: Codable, Equatable, Sendable {
    var schema = HistorySchema.version
    var operations: [LibraryOperation] = []
    var revisions: [RevisionHeader] = []
    var snapshots: [NamedSnapshot] = []
}

struct UndoLink: Codable, Equatable, Sendable {
    let operation: UUID
    let undo: UUID
    let at: Date
}

struct LibraryHeads: Codable, Equatable, Sendable {
    var schema = HistorySchema.version
    var heads: [RevisionHeader] = []
    var lastLive: [RevisionHeader] = []
    var snapshots: [NamedSnapshot] = []
    var undone: [UndoLink] = []
}

struct LibraryMonth: Equatable, Sendable {
    var operations: [String: LibraryOperation] = [:]
    var versions: [String: RevisionHeader] = [:]
}

struct PlaylistChangeInput: Sendable {
    let playlistID: UUID
    let before: PlaylistState?
    let after: PlaylistState?
}
