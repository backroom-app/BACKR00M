import Foundation
import Observation

@MainActor
@Observable
final class HistoryStore {
    static let shared = HistoryStore(folder: DatabaseStore.folder.appendingPathComponent(HistoryStore.folderName, isDirectory: true),
                                     backups: AppDataRegistry.backupURL("History").deletingLastPathComponent())

    static let folderName = "History"
    static let itemBuckets = 16

    struct UndoOffer: Identifiable, Equatable {
        let id: UUID
        let text: String
        let at: Date
    }

    enum Outcome: Equatable {
        case done(String)
        case nothing(String)
        case failed(String)

        var message: String {
            switch self {
            case .done(let text), .nothing(let text), .failed(let text): text
            }
        }
    }

    private(set) var ledger = LibraryLedger()
    private(set) var sessions: [SessionHeader] = []
    private(set) var isLoaded = false
    private(set) var revision = 0
    var undoOffer: UndoOffer?

    @ObservationIgnored private let libraryFile: SavedFile<LibraryIndex>
    @ObservationIgnored private let sessionFile: SavedFile<SessionIndex>
    @ObservationIgnored private let activeFile: SavedFile<ListeningSession>
    @ObservationIgnored private let revisionFolder: SavedFolder<[String: RevisionItems]>
    @ObservationIgnored private let sessionFolder: SavedFolder<[String: ListeningSession]>
    @ObservationIgnored private let itemFolder: SavedFolder<[String: MediaItem]>
    @ObservationIgnored private var revisionChunks: [String: [String: RevisionItems]] = [:]
    @ObservationIgnored private var sessionChunks: [String: [String: ListeningSession]] = [:]
    @ObservationIgnored private var itemTable: [Int: [String: MediaItem]] = [:]
    @ObservationIgnored private var held: [@MainActor () -> Void] = []
    @ObservationIgnored private var loading: Task<Void, Never>?
    private var landedActive: ListeningSession?

    private struct Saved: Sendable {
        let library: LibraryIndex?
        let sessions: SessionIndex?
        let active: ListeningSession?
    }

    init(folder: URL, backups: URL) {
        func file<Value: Codable & Sendable>(_ name: String) -> SavedFile<Value> {
            SavedFile(url: folder.appendingPathComponent(name),
                      backupURL: backups.appendingPathComponent("History \(name)"), format: .json)
        }
        libraryFile = file("Library.json")
        sessionFile = file("Sessions.json")
        activeFile = file("Current Session.json")
        revisionFolder = SavedFolder(directory: folder)
        sessionFolder = SavedFolder(directory: folder)
        itemFolder = SavedFolder(directory: folder)
        let library = libraryFile
        let sessions = sessionFile
        let active = activeFile
        loading = Task { [weak self] in
            let saved = await Work.background(.utility) {
                Saved(library: library.value, sessions: sessions.value, active: active.value)
            }
            self?.land(saved)
        }
    }

    func loaded() async {
        await loading?.value
    }

    var activeSession: ListeningSession? { landedActive }

    private func land(_ saved: Saved) {
        if let library = saved.library, library.schema <= HistorySchema.version {
            ledger = LibraryLedger(index: library)
        }
        if let index = saved.sessions, index.schema <= HistorySchema.version {
            sessions = index.sessions
        }
        landedActive = saved.active
        isLoaded = true
        let waiting = held
        held = []
        for action in waiting { action() }
        revision += 1
    }

    private func whenLoaded(_ action: @escaping @MainActor () -> Void) {
        if isLoaded { action() } else { held.append(action) }
    }

    static func chunk(_ date: Date) -> String {
        SessionCalendar.chunk(for: date)
    }

    private static func revisionFile(_ chunk: String) -> String { "Revisions \(chunk).json" }
    private static func sessionFile(_ chunk: String) -> String { "Sessions \(chunk).json" }
    private static func itemFile(_ bucket: Int) -> String { "Songs \(bucket).json" }

    func state(of playlist: UserPlaylist?) -> PlaylistState? {
        playlist.map { PlaylistState(name: $0.name, items: $0.items.map(\.id)) }
    }

    func baseline(_ playlists: [UserPlaylist]) {
        whenLoaded { [self] in
            let missing = playlists.filter { !LibraryLedger.matches(ledger.head(of: $0.id), state(of: $0)) }
            guard !missing.isEmpty else { return }
            write(.baseline, missing.map { ($0.id, nil as UserPlaylist?, $0) }, at: Date(), offerUndo: false, forceBaseline: true)
        }
    }

    @discardableResult
    func record(_ kind: LibraryOperation.Kind,
                _ changes: [(id: UUID, before: UserPlaylist?, after: UserPlaylist?)],
                undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) -> UUID {
        let id = UUID()
        let date = Date()
        whenLoaded { [self] in
            write(kind, changes, at: date, id: id, undoes: undoes, restoredFrom: restoredFrom, label: label,
                  offerUndo: Self.offersUndo(kind))
        }
        return id
    }

    private static func offersUndo(_ kind: LibraryOperation.Kind) -> Bool {
        switch kind {
        case .delete, .remove, .move, .reorder, .restore, .rename: true
        case .baseline, .create, .add, .edit, .undo: false
        }
    }

    private func write(_ kind: LibraryOperation.Kind,
                       _ changes: [(id: UUID, before: UserPlaylist?, after: UserPlaylist?)],
                       at date: Date, id: UUID = UUID(), undoes: UUID? = nil, restoredFrom: UUID? = nil,
                       label: String? = nil, offerUndo: Bool, forceBaseline: Bool = false) {
        register(changes.flatMap { ($0.before?.items ?? []) + ($0.after?.items ?? []) })
        let inputs = changes.map { change in
            PlaylistChangeInput(playlistID: change.id,
                                before: forceBaseline ? nil : state(of: change.before),
                                after: state(of: change.after))
        }
        let chunk = Self.chunk(date)
        guard let recorded = ledger.record(kind, changes: inputs, at: date, chunk: chunk, id: id,
                                           undoes: undoes, restoredFrom: restoredFrom, label: label) else { return }
        var payload = revisionChunk(chunk)
        for (revisionID, items) in recorded.items { payload[revisionID.uuidString] = items }
        revisionChunks[chunk] = payload
        revisionFolder.save(payload, as: Self.revisionFile(chunk))
        libraryFile.save(ledger.index)
        if offerUndo { undoOffer = UndoOffer(id: recorded.operation.id, text: OperationText.describe(recorded.operation), at: date) }
        revision += 1
    }

    private func revisionChunk(_ chunk: String) -> [String: RevisionItems] {
        if let cached = revisionChunks[chunk] { return cached }
        let loaded = revisionFolder.value(Self.revisionFile(chunk)) ?? [:]
        revisionChunks[chunk] = loaded
        return loaded
    }

    private func loadRevisionChunks(_ chunks: Set<String>) async {
        for chunk in chunks where revisionChunks[chunk] == nil {
            let loaded = await revisionFolder.load(Self.revisionFile(chunk)) ?? [:]
            if revisionChunks[chunk] == nil { revisionChunks[chunk] = loaded }
        }
    }

    func rebuild(_ revisionID: UUID) async -> LibraryLedger.Rebuilt {
        await loaded()
        guard let chain = ledger.chain(of: revisionID) else { return .unreadable }
        await loadRevisionChunks(Set(chain.map(\.chunk)))
        return ledger.rebuild(revisionID) { [revisionChunks] id in
            chain.first { $0.id == id }.flatMap { revisionChunks[$0.chunk]?[id.uuidString] }
        }
    }

    func register(_ items: [MediaItem]) {
        var touched: Set<Int> = []
        for item in items {
            let bucket = HistoryHash.bucket(item.id, of: Self.itemBuckets)
            var table = itemBucket(bucket)
            guard table[item.id] != item else { continue }
            table[item.id] = item
            itemTable[bucket] = table
            touched.insert(bucket)
        }
        for bucket in touched {
            itemFolder.save(itemTable[bucket] ?? [:], as: Self.itemFile(bucket))
        }
    }

    private func itemBucket(_ bucket: Int) -> [String: MediaItem] {
        if let cached = itemTable[bucket] { return cached }
        let loaded = itemFolder.value(Self.itemFile(bucket)) ?? [:]
        itemTable[bucket] = loaded
        return loaded
    }

    func items(_ ids: [String]) async -> [String: MediaItem] {
        let buckets = Set(ids.map { HistoryHash.bucket($0, of: Self.itemBuckets) })
        for bucket in buckets where itemTable[bucket] == nil {
            let loaded = await itemFolder.load(Self.itemFile(bucket)) ?? [:]
            if itemTable[bucket] == nil { itemTable[bucket] = loaded }
        }
        var found: [String: MediaItem] = [:]
        for id in ids {
            if let live = LibraryState.shared.song(id) {
                found[id] = live
            } else if let kept = itemTable[HistoryHash.bucket(id, of: Self.itemBuckets)]?[id] {
                found[id] = kept
            }
        }
        return found
    }

    nonisolated static func isAvailable(_ item: MediaItem?) -> Bool {
        guard let item else { return false }
        guard case .localFile(let url) = item.source else { return true }
        return FileManager.default.fileExists(atPath: url.path)
    }

    func undo(_ operationID: UUID) async -> Outcome {
        await loaded()
        guard let operation = ledger.operation(operationID) else { return .failed("This change is no longer in your history.") }
        guard ledger.undoneBy(operationID) == nil else { return .nothing("This change was already undone.") }
        var targets: [(UUID, PlaylistState?)] = []
        var conflicts: [String] = []
        for revisionID in operation.revisions {
            guard let header = ledger.header(revisionID) else { continue }
            let after = await stateOrNil(revisionID)
            var before = Loaded.value(nil)
            if let parent = header.parent { before = await stateOrNil(parent) }
            if case .failed = after { return .failed("Part of this change could not be read.") }
            if case .failed = before { return .failed("Part of this change could not be read.") }
            let current = state(of: PlaylistStore.shared.playlist(header.playlistID))
            switch PlaylistMerge.reverting(before: before.value, after: after.value, current: current) {
            case .apply(let next): targets.append((header.playlistID, next))
            case .nothing: break
            case .conflict(let reason): conflicts.append(reason)
            }
        }
        guard !targets.isEmpty else {
            return conflicts.first.map { .failed("Can't undo: \($0)") } ?? .nothing("Nothing left to undo.")
        }
        let applied = await PlaylistStore.shared.applyHistory(targets, kind: .undo, undoes: operationID)
        guard applied else { return .failed("Some songs in this change are no longer known, so it was left as is.") }
        if undoOffer?.id == operationID { undoOffer = nil }
        return .done("Undone")
    }

    func restore(_ revisionID: UUID, label: String?) async -> Outcome {
        guard let header = ledger.header(revisionID) else { return .failed("This version is no longer in your history.") }
        switch await rebuild(revisionID) {
        case .unreadable:
            return .failed("This version could not be read.")
        case .deleted:
            return .nothing("This version is the deleted playlist.")
        case .state(let target):
            if state(of: PlaylistStore.shared.playlist(header.playlistID)) == target {
                return .nothing("This is already the current version.")
            }
            let applied = await PlaylistStore.shared.applyHistory([(header.playlistID, target)], kind: .restore,
                                                                  restoredFrom: revisionID,
                                                                  label: label ?? header.at.formatted(date: .abbreviated, time: .shortened))
            return applied ? .done("Restored") : .failed("Some songs in this version are no longer known.")
        }
    }

    private enum Loaded {
        case value(PlaylistState?)
        case failed

        var value: PlaylistState? {
            if case .value(let state) = self { return state }
            return nil
        }
    }

    private func stateOrNil(_ revisionID: UUID) async -> Loaded {
        switch await rebuild(revisionID) {
        case .state(let state): .value(state)
        case .deleted: .value(nil)
        case .unreadable: .failed
        }
    }

    func addSnapshot(named name: String, playlist: UUID, revision: UUID? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let target = revision.flatMap(ledger.header) ?? ledger.head(of: playlist),
              target.playlistID == playlist, !target.isDeleted else { return }
        ledger.addSnapshot(NamedSnapshot(id: UUID(), playlistID: playlist, revision: target.id, name: trimmed, at: Date()))
        libraryFile.save(ledger.index)
        revision += 1
    }

    func renameSnapshot(_ id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        ledger.renameSnapshot(id, to: trimmed)
        libraryFile.save(ledger.index)
        revision += 1
    }

    func removeSnapshot(_ id: UUID) {
        ledger.removeSnapshot(id)
        libraryFile.save(ledger.index)
        revision += 1
    }

    func erasePlaylistHistory(_ playlistID: UUID) {
        let gone = ledger.forget(playlist: playlistID)
        for chunk in Set(gone.map(\.chunk)) {
            var payload = revisionChunk(chunk)
            for header in gone { payload[header.id.uuidString] = nil }
            revisionChunks[chunk] = payload
            revisionFolder.save(payload, as: Self.revisionFile(chunk))
        }
        libraryFile.save(ledger.index)
        if let current = PlaylistStore.shared.playlist(playlistID) { baseline([current]) }
        undoOffer = nil
        revision += 1
        Task { await pruneItems() }
    }

    func eraseLibraryHistory() {
        for chunk in Set(ledger.index.revisions.map(\.chunk)) {
            revisionFolder.remove(Self.revisionFile(chunk))
        }
        revisionChunks = [:]
        ledger = LibraryLedger()
        libraryFile.save(ledger.index)
        undoOffer = nil
        revision += 1
        baseline(PlaylistStore.shared.playlists)
        Task { await pruneItems() }
    }

    func pruneItems() async {
        await loaded()
        var keep = Set(PlaylistStore.shared.playlists.flatMap { $0.items.map(\.id) })
        for header in sessions {
            if let session = await session(header.id) { keep.formUnion(session.queue + session.listOrder + session.playedIDs) }
        }
        if let active = landedActive { keep.formUnion(active.queue + active.listOrder) }
        let chunks = Set(ledger.index.revisions.map(\.chunk))
        await loadRevisionChunks(chunks)
        for chunk in chunks {
            for payload in (revisionChunks[chunk] ?? [:]).values {
                keep.formUnion(payload.full ?? [])
                keep.formUnion(payload.delta?.inserted.map(\.id) ?? [])
            }
        }
        for bucket in 0..<Self.itemBuckets {
            if itemTable[bucket] == nil { itemTable[bucket] = await itemFolder.load(Self.itemFile(bucket)) ?? [:] }
            let table = itemTable[bucket] ?? [:]
            let kept = table.filter { keep.contains($0.key) }
            guard kept.count != table.count else { continue }
            itemTable[bucket] = kept
            if kept.isEmpty {
                itemFolder.remove(Self.itemFile(bucket))
            } else {
                itemFolder.save(kept, as: Self.itemFile(bucket))
            }
        }
    }

    func commit(_ session: ListeningSession) {
        whenLoaded { [self] in
            guard SessionTracker.keeps(session) else { return }
            let chunk = Self.chunk(session.startedAt)
            var payload = sessionChunk(chunk)
            payload[session.id.uuidString] = session
            sessionChunks[chunk] = payload
            sessionFolder.save(payload, as: Self.sessionFile(chunk))
            sessions.removeAll { $0.id == session.id }
            sessions.append(SessionHeader(session, chunk: chunk))
            sessionFile.save(SessionIndex(sessions: sessions))
            revision += 1
        }
    }

    func saveActive(_ session: ListeningSession?) {
        landedActive = session
        if let session { activeFile.save(session) } else { activeFile.remove() }
    }

    private func sessionChunk(_ chunk: String) -> [String: ListeningSession] {
        if let cached = sessionChunks[chunk] { return cached }
        let loaded = sessionFolder.value(Self.sessionFile(chunk)) ?? [:]
        sessionChunks[chunk] = loaded
        return loaded
    }

    func session(_ id: UUID) async -> ListeningSession? {
        await loaded()
        if landedActive?.id == id { return landedActive }
        guard let header = sessions.first(where: { $0.id == id }) else { return nil }
        if sessionChunks[header.chunk] == nil {
            let loaded = await sessionFolder.load(Self.sessionFile(header.chunk)) ?? [:]
            if sessionChunks[header.chunk] == nil { sessionChunks[header.chunk] = loaded }
        }
        return sessionChunks[header.chunk]?[id.uuidString]
    }

    func deleteSession(_ id: UUID) {
        guard let header = sessions.first(where: { $0.id == id }) else { return }
        var payload = sessionChunk(header.chunk)
        payload[id.uuidString] = nil
        sessionChunks[header.chunk] = payload
        if payload.isEmpty {
            sessionFolder.remove(Self.sessionFile(header.chunk))
        } else {
            sessionFolder.save(payload, as: Self.sessionFile(header.chunk))
        }
        sessions.removeAll { $0.id == id }
        for index in sessions.indices where sessions[index].parent == id {
            sessions[index].parent = nil
        }
        sessionFile.save(SessionIndex(sessions: sessions))
        revision += 1
    }

    func eraseSessions() {
        for chunk in Set(sessions.map(\.chunk)) { sessionFolder.remove(Self.sessionFile(chunk)) }
        sessionChunks = [:]
        sessions = []
        sessionFile.save(SessionIndex())
        revision += 1
        Task { await pruneItems() }
    }
}
