import Foundation

struct LibraryLedger: Sendable {
    static let snapshotEvery = 32

    struct Recorded: Sendable {
        let operation: LibraryOperation
        let headers: [RevisionHeader]
        let items: [UUID: RevisionItems]
    }

    enum Rebuilt: Equatable, Sendable {
        case state(PlaylistState)
        case deleted
        case unreadable
    }

    private(set) var index: LibraryIndex
    private var headerAt: [UUID: Int] = [:]
    private var heads: [UUID: UUID] = [:]
    private var playlistRevisions: [UUID: [Int]] = [:]
    private var operationAt: [UUID: Int] = [:]
    private var undoneBy: [UUID: UUID] = [:]

    init(index: LibraryIndex = LibraryIndex()) {
        self.index = index
        reindex()
    }

    private mutating func reindex() {
        headerAt = [:]
        heads = [:]
        playlistRevisions = [:]
        operationAt = [:]
        undoneBy = [:]
        for (at, header) in index.revisions.enumerated() {
            headerAt[header.id] = at
            heads[header.playlistID] = header.id
            playlistRevisions[header.playlistID, default: []].append(at)
        }
        for (at, operation) in index.operations.enumerated() {
            operationAt[operation.id] = at
            if let target = operation.undoes { undoneBy[target] = operation.id }
        }
    }

    func header(_ id: UUID) -> RevisionHeader? {
        headerAt[id].map { index.revisions[$0] }
    }

    func operation(_ id: UUID) -> LibraryOperation? {
        operationAt[id].map { index.operations[$0] }
    }

    func head(of playlistID: UUID) -> RevisionHeader? {
        heads[playlistID].flatMap(header)
    }

    func revisions(of playlistID: UUID) -> [RevisionHeader] {
        (playlistRevisions[playlistID] ?? []).reversed().map { index.revisions[$0] }
    }

    func snapshots(of playlistID: UUID) -> [NamedSnapshot] {
        index.snapshots.filter { $0.playlistID == playlistID }.sorted { $0.at > $1.at }
    }

    var changes: [LibraryOperation] {
        index.operations.filter { $0.kind != .baseline }.reversed()
    }

    var deletedPlaylists: [RevisionHeader] {
        heads.values.compactMap(header).filter(\.isDeleted).sorted { $0.at > $1.at }
    }

    func undoneBy(_ operationID: UUID) -> UUID? {
        undoneBy[operationID]
    }

    func contains(_ operationID: UUID) -> Bool {
        operationAt[operationID] != nil
    }

    func chain(of id: UUID) -> [RevisionHeader]? {
        var chain: [RevisionHeader] = []
        var current = header(id)
        while let step = current {
            chain.append(step)
            if step.depth == 0 { return chain }
            current = step.parent.flatMap(header)
        }
        return nil
    }

    func rebuild(_ id: UUID, items: (UUID) -> RevisionItems?) -> Rebuilt {
        guard let chain = chain(of: id), let target = chain.first, let base = chain.last else { return .unreadable }
        if target.isDeleted { return .deleted }
        guard var list = items(base.id)?.full else { return .unreadable }
        for step in chain.dropLast().reversed() {
            guard let delta = items(step.id)?.delta, let next = delta.applied(to: list) else { return .unreadable }
            list = next
        }
        guard HistoryHash.sequence(list) == target.sequenceHash, let name = target.name else { return .unreadable }
        return .state(PlaylistState(name: name, items: list))
    }

    static func matches(_ header: RevisionHeader?, _ state: PlaylistState?, sequence: String? = nil) -> Bool {
        guard let header else { return false }
        guard let state else { return header.isDeleted }
        return header.name == state.name && header.count == state.items.count
            && header.sequenceHash == (sequence ?? HistoryHash.sequence(state.items))
    }

    mutating func record(_ kind: LibraryOperation.Kind,
                         changes: [PlaylistChangeInput],
                         at date: Date,
                         chunk: String,
                         id: UUID = UUID(),
                         undoes: UUID? = nil,
                         restoredFrom: UUID? = nil,
                         label: String? = nil) -> Recorded? {
        guard !contains(id) else { return nil }
        var headers: [RevisionHeader] = []
        var items: [UUID: RevisionItems] = [:]
        var kept: [PlaylistChangeInput] = []
        for change in changes {
            let parent = head(of: change.playlistID)
            let sequence = HistoryHash.sequence(change.after?.items ?? [])
            if Self.matches(parent, change.after, sequence: sequence) { continue }
            if parent == nil, change.after == nil { continue }
            let (header, payload) = Self.revision(for: change, parent: parent, operation: id, at: date, chunk: chunk,
                                                  sequence: sequence)
            headers.append(header)
            items[header.id] = payload
            kept.append(change)
            heads[change.playlistID] = header.id
            headerAt[header.id] = index.revisions.count
            playlistRevisions[change.playlistID, default: []].append(index.revisions.count)
            index.revisions.append(header)
        }
        guard !headers.isEmpty else { return nil }
        let undone = undoes.flatMap(operation)
        let operation = LibraryOperation(id: id, kind: kind, at: date,
                                         revisions: headers.map(\.id),
                                         playlists: kept.map(\.playlistID),
                                         summary: Self.summary(kind, kept, label: label),
                                         undoes: undoes, undoneKind: undone?.kind,
                                         restoredFrom: restoredFrom)
        operationAt[id] = index.operations.count
        index.operations.append(operation)
        if let undoes { undoneBy[undoes] = id }
        return Recorded(operation: operation, headers: headers, items: items)
    }

    private static func revision(for change: PlaylistChangeInput, parent: RevisionHeader?,
                                 operation: UUID, at date: Date, chunk: String,
                                 sequence: String) -> (RevisionHeader, RevisionItems) {
        let list = change.after?.items ?? []
        var depth = 0
        var payload = RevisionItems(full: list)
        if let parent, let before = change.before, let after = change.after, !parent.isDeleted,
           matches(parent, before), parent.depth + 1 < snapshotEvery {
            let delta = ItemDelta(from: before.items, to: after.items)
            if delta.size < max(after.items.count, 1) {
                depth = parent.depth + 1
                payload = RevisionItems(delta: delta)
            }
        }
        let header = RevisionHeader(id: UUID(), playlistID: change.playlistID, parent: parent?.id,
                                    operation: operation, at: date, chunk: chunk, count: list.count,
                                    name: change.after?.name, depth: depth,
                                    contentHash: HistoryHash.content(list),
                                    sequenceHash: sequence)
        return (header, payload)
    }

    static func summary(_ kind: LibraryOperation.Kind, _ changes: [PlaylistChangeInput], label: String?) -> OperationSummary {
        func name(_ change: PlaylistChangeInput?) -> String { change?.after?.name ?? change?.before?.name ?? "" }
        var summary = OperationSummary(playlist: name(changes.last), label: label)
        if kind == .move, changes.count == 2 {
            summary.otherPlaylist = name(changes[0])
        }
        for change in changes {
            let before = change.before?.items ?? []
            let after = change.after?.items ?? []
            let beforeSet = Set(before)
            let afterSet = Set(after)
            if kind != .move || change.playlistID == changes.last?.playlistID {
                summary.added += after.filter { !beforeSet.contains($0) }.count
            }
            if kind != .move {
                summary.removed += before.filter { !afterSet.contains($0) }.count
            }
            summary.moved += PlaylistMerge.movedCount(from: before, to: after)
            if let old = change.before?.name, let new = change.after?.name, old != new { summary.oldName = old }
        }
        return summary
    }

    mutating func addSnapshot(_ snapshot: NamedSnapshot) {
        guard header(snapshot.revision) != nil else { return }
        index.snapshots.removeAll { $0.id == snapshot.id }
        index.snapshots.append(snapshot)
    }

    mutating func renameSnapshot(_ id: UUID, to name: String) {
        guard let at = index.snapshots.firstIndex(where: { $0.id == id }) else { return }
        index.snapshots[at].name = name
    }

    mutating func removeSnapshot(_ id: UUID) {
        index.snapshots.removeAll { $0.id == id }
    }

    mutating func forget(playlist playlistID: UUID) -> [RevisionHeader] {
        let gone = index.revisions.filter { $0.playlistID == playlistID }
        index.revisions.removeAll { $0.playlistID == playlistID }
        index.snapshots.removeAll { $0.playlistID == playlistID }
        index.operations.removeAll { $0.playlists.contains(playlistID) }
        reindex()
        return gone
    }
}
