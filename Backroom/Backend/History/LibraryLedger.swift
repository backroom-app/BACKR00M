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

    enum Walk: Equatable, Sendable {
        case complete([RevisionHeader])
        case needs(String)
        case broken
    }

    struct Forgotten: Sendable {
        var revisions: [RevisionHeader] = []
        var operations: [String: [UUID]] = [:]
    }

    private struct Entry: Sendable {
        let operation: LibraryOperation
        let month: String
    }

    private var headers: [UUID: RevisionHeader] = [:]
    private var entries: [UUID: Entry] = [:]
    private var timeline: [UUID] = []
    private var heads: [UUID: RevisionHeader] = [:]
    private var lastLiveHeads: [UUID: RevisionHeader] = [:]
    private var undone: [UUID: UndoLink] = [:]
    private var snapshots: [NamedSnapshot] = []
    private(set) var months: Set<String> = []

    init(heads saved: LibraryHeads = LibraryHeads()) {
        for header in saved.heads + saved.lastLive { headers[header.id] = header }
        for header in saved.heads { heads[header.playlistID] = header }
        for header in saved.lastLive where heads[header.playlistID]?.isDeleted == true {
            lastLiveHeads[header.playlistID] = header
        }
        for link in saved.undone { undone[link.operation] = link }
        snapshots = saved.snapshots
    }

    var saved: LibraryHeads {
        LibraryHeads(heads: heads.values.sorted(by: Self.byPlaylist),
                     lastLive: lastLiveHeads.values.sorted(by: Self.byPlaylist),
                     snapshots: snapshots,
                     undone: undone.values.sorted { $0.operation.uuidString < $1.operation.uuidString })
    }

    private static func byPlaylist(_ first: RevisionHeader, _ second: RevisionHeader) -> Bool {
        first.playlistID.uuidString < second.playlistID.uuidString
    }

    private static func later(_ first: RevisionHeader, than second: RevisionHeader) -> Bool {
        (first.at, first.id.uuidString) > (second.at, second.id.uuidString)
    }

    func header(_ id: UUID) -> RevisionHeader? {
        headers[id]
    }

    func operation(_ id: UUID) -> LibraryOperation? {
        entries[id]?.operation
    }

    func month(of operationID: UUID) -> String? {
        entries[operationID]?.month
    }

    func head(of playlistID: UUID) -> RevisionHeader? {
        heads[playlistID]
    }

    func lastLive(of playlistID: UUID) -> RevisionHeader? {
        lastLiveHeads[playlistID]
    }

    func hasLoaded(_ month: String) -> Bool {
        months.contains(month)
    }

    func revisions(of playlistID: UUID) -> [RevisionHeader] {
        var list: [RevisionHeader] = []
        var seen: Set<UUID> = []
        var current = heads[playlistID]
        while let step = current, seen.insert(step.id).inserted {
            list.append(step)
            current = step.parent.flatMap { headers[$0] }
        }
        return list
    }

    func snapshots(of playlistID: UUID) -> [NamedSnapshot] {
        snapshots.filter { $0.playlistID == playlistID }.sorted { $0.at > $1.at }
    }

    var changes: [LibraryOperation] {
        changes(since: nil)
    }

    func changes(since month: String?) -> [LibraryOperation] {
        timeline.reversed().compactMap { id in
            guard let entry = entries[id], entry.operation.kind != .baseline else { return nil }
            if let month, entry.month < month { return nil }
            return entry.operation
        }
    }

    var deletedPlaylists: [RevisionHeader] {
        heads.values.filter(\.isDeleted).sorted { Self.later($0, than: $1) }
    }

    func undoLink(_ operationID: UUID) -> UndoLink? {
        undone[operationID]
    }

    func undoneBy(_ operationID: UUID) -> UUID? {
        undone[operationID]?.undo
    }

    func contains(_ operationID: UUID) -> Bool {
        entries[operationID] != nil
    }

    func chain(of id: UUID) -> [RevisionHeader]? {
        if case .complete(let chain) = walkToBase(id) { return chain }
        return nil
    }

    func walkToBase(_ id: UUID) -> Walk {
        walk(from: headers[id]) { $0.depth == 0 }
    }

    func walkToFirst(of playlistID: UUID) -> Walk {
        guard let head = heads[playlistID] else { return .complete([]) }
        return walk(from: head) { $0.parent == nil }
    }

    private func walk(from start: RevisionHeader?, until done: (RevisionHeader) -> Bool) -> Walk {
        var chain: [RevisionHeader] = []
        var seen: Set<UUID> = []
        var current = start
        while let step = current {
            guard seen.insert(step.id).inserted else { return .broken }
            chain.append(step)
            if done(step) { return .complete(chain) }
            guard let parent = step.parent else { return .broken }
            if let next = headers[parent] {
                current = next
            } else if let month = step.parentChunk, !months.contains(month) {
                return .needs(month)
            } else {
                return .broken
            }
        }
        return .broken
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
        var recorded: [RevisionHeader] = []
        var items: [UUID: RevisionItems] = [:]
        var kept: [PlaylistChangeInput] = []
        for change in changes {
            let parent = heads[change.playlistID]
            let sequence = HistoryHash.sequence(change.after?.items ?? [])
            if Self.matches(parent, change.after, sequence: sequence) { continue }
            if parent == nil, change.after == nil { continue }
            let (header, payload) = Self.revision(for: change, parent: parent, operation: id, at: date, chunk: chunk,
                                                  sequence: sequence)
            recorded.append(header)
            items[header.id] = payload
            kept.append(change)
            advance(header)
        }
        guard !recorded.isEmpty else { return nil }
        let undone = undoes.flatMap { entries[$0]?.operation }
        let operation = LibraryOperation(id: id, kind: kind, at: date,
                                         revisions: recorded.map(\.id),
                                         playlists: kept.map(\.playlistID),
                                         summary: Self.summary(kind, kept, label: label),
                                         undoes: undoes, undoneKind: undone?.kind,
                                         restoredFrom: restoredFrom)
        insert([operation], month: chunk)
        return Recorded(operation: operation, headers: recorded, items: items)
    }

    @discardableResult
    mutating func absorb(_ month: String, operations: [LibraryOperation], versions: [RevisionHeader]) -> Bool {
        guard months.insert(month).inserted else { return false }
        for header in versions where headers[header.id] == nil {
            headers[header.id] = header
        }
        insert(operations, month: month)
        return catchUp(versions)
    }

    private mutating func advance(_ header: RevisionHeader) {
        headers[header.id] = header
        let previous = heads[header.playlistID]
        heads[header.playlistID] = header
        if !header.isDeleted {
            lastLiveHeads[header.playlistID] = nil
        } else if let previous, !previous.isDeleted {
            lastLiveHeads[header.playlistID] = previous
        }
    }

    private mutating func insert(_ operations: [LibraryOperation], month: String) {
        let start = timeline.count
        for operation in operations where entries[operation.id] == nil {
            entries[operation.id] = Entry(operation: operation, month: month)
            timeline.append(operation.id)
            if let target = operation.undoes, undone[target] == nil {
                undone[target] = UndoLink(operation: target, undo: operation.id, at: operation.at)
            }
        }
        let added = timeline.count - start
        guard added > 0, timeline.count > 1 else { return }
        let entries = entries
        func earlier(_ first: UUID, _ second: UUID) -> Bool {
            guard let one = entries[first]?.operation, let two = entries[second]?.operation else { return false }
            return (one.at, one.id.uuidString) < (two.at, two.id.uuidString)
        }
        if added == 1, start > 0, !earlier(timeline[start], timeline[start - 1]) { return }
        timeline.sort(by: earlier)
    }

    private mutating func catchUp(_ versions: [RevisionHeader]) -> Bool {
        var children: [UUID: RevisionHeader] = [:]
        for header in versions {
            guard let parent = header.parent else { continue }
            if let other = children[parent], Self.later(other, than: header) { continue }
            children[parent] = header
        }
        guard !children.isEmpty else { return false }
        var moved = false
        for playlistID in Array(heads.keys) {
            var seen: Set<UUID> = []
            while let head = heads[playlistID], seen.insert(head.id).inserted,
                  let next = children[head.id], next.playlistID == playlistID {
                advance(next)
                moved = true
            }
        }
        return moved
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
                                    sequenceHash: sequence, parentChunk: parent?.chunk)
        return (header, payload)
    }

    static func summary(_ kind: LibraryOperation.Kind, _ changes: [PlaylistChangeInput], label: String?) -> OperationSummary {
        func name(_ change: PlaylistChangeInput?) -> String { change?.after?.name ?? change?.before?.name ?? "" }
        var summary = OperationSummary(playlist: name(changes.last), label: label)
        if kind == .move, changes.count == 2 {
            summary.otherPlaylist = name(changes[0])
        }
        for change in changes {
            let diff = PlaylistDiff(kind, before: change.before, after: change.after)
            if kind != .move || change.playlistID == changes.last?.playlistID {
                summary.added += diff.added.count
            }
            if kind != .move {
                summary.removed += diff.removed.count
            }
            summary.moved += diff.moved
            if let old = change.before?.name, let new = change.after?.name, old != new { summary.oldName = old }
        }
        return summary
    }

    mutating func addSnapshot(_ snapshot: NamedSnapshot) {
        guard headers[snapshot.revision] != nil else { return }
        snapshots.removeAll { $0.id == snapshot.id }
        snapshots.append(snapshot)
    }

    mutating func renameSnapshot(_ id: UUID, to name: String) {
        guard let at = snapshots.firstIndex(where: { $0.id == id }) else { return }
        snapshots[at].name = name
    }

    mutating func removeSnapshot(_ id: UUID) {
        snapshots.removeAll { $0.id == id }
    }

    mutating func forget(playlist playlistID: UUID) -> Forgotten {
        var gone = Forgotten()
        gone.revisions = headers.values.filter { $0.playlistID == playlistID }
        for header in gone.revisions { headers[header.id] = nil }
        heads[playlistID] = nil
        lastLiveHeads[playlistID] = nil
        snapshots.removeAll { $0.playlistID == playlistID }
        var removed: Set<UUID> = []
        for (id, entry) in entries where entry.operation.playlists.contains(playlistID) {
            removed.insert(id)
            gone.operations[entry.month, default: []].append(id)
        }
        for id in removed { entries[id] = nil }
        timeline.removeAll { removed.contains($0) }
        for (target, link) in undone where removed.contains(link.undo) {
            undone[target] = nil
        }
        return gone
    }

    static func split(_ old: LibraryIndex,
                      month: (Date) -> String = { SessionCalendar.chunk(for: $0) }) -> (heads: LibraryHeads, months: [String: LibraryMonth]) {
        var ledger = LibraryLedger()
        var months: [String: LibraryMonth] = [:]
        let chunks = Dictionary(old.revisions.map { ($0.id, $0.chunk) }, uniquingKeysWith: { _, last in last })
        for var header in old.revisions {
            header.parentChunk = header.parent.flatMap { chunks[$0] }
            ledger.advance(header)
            months[header.chunk, default: LibraryMonth()].versions[header.id.uuidString] = header
        }
        for operation in old.operations {
            let home = operation.revisions.lazy.compactMap { chunks[$0] }.first ?? month(operation.at)
            months[home, default: LibraryMonth()].operations[operation.id.uuidString] = operation
        }
        for (home, contents) in months {
            ledger.insert(Array(contents.operations.values), month: home)
        }
        for snapshot in old.snapshots { ledger.addSnapshot(snapshot) }
        return (ledger.saved, months)
    }

    static func recovered(_ months: [String: LibraryMonth]) -> LibraryLedger {
        var ledger = LibraryLedger()
        for (key, contents) in months {
            ledger.absorb(key, operations: Array(contents.operations.values), versions: Array(contents.versions.values))
        }
        let parents = Set(ledger.headers.values.compactMap(\.parent))
        var tips: [UUID: RevisionHeader] = [:]
        for header in ledger.headers.values where !parents.contains(header.id) {
            if let other = tips[header.playlistID], later(other, than: header) { continue }
            tips[header.playlistID] = header
        }
        for tip in tips.values {
            var chain: [RevisionHeader] = []
            var seen: Set<UUID> = []
            var current: RevisionHeader? = tip
            while let step = current, seen.insert(step.id).inserted {
                chain.append(step)
                current = step.parent.flatMap { ledger.headers[$0] }
            }
            for step in chain.reversed() { ledger.advance(step) }
        }
        return ledger
    }
}
