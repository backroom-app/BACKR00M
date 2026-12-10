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
    private(set) var changesFrom: String?
    var undoOffer: UndoOffer?

    @ObservationIgnored private let headsFile: SavedFile<LibraryHeads>
    @ObservationIgnored private let oldLibraryFile: SavedFile<LibraryIndex>
    @ObservationIgnored private let sessionFile: SavedFile<SessionIndex>
    @ObservationIgnored private let activeFile: SavedFile<ListeningSession>
    @ObservationIgnored private let changeChunks: HistoryChunks<LibraryOperation>
    @ObservationIgnored private let versionChunks: HistoryChunks<RevisionHeader>
    @ObservationIgnored private let revisionChunks: HistoryChunks<RevisionItems>
    @ObservationIgnored private let sessionChunks: HistoryChunks<ListeningSession>
    @ObservationIgnored private let itemChunks: HistoryChunks<MediaItem>
    @ObservationIgnored private var held: [@MainActor () -> Void] = []
    @ObservationIgnored private var loading: Task<Void, Never>?
    @ObservationIgnored private var libraryIsNewer = false
    @ObservationIgnored private var sessionsAreNewer = false
    @ObservationIgnored private var knownMonths: Set<String> = []
    @ObservationIgnored private var monthLoads: [String: Task<Void, Never>] = [:]
    @ObservationIgnored private var generation = 0
    private var landedActive: ListeningSession?

    private struct Opened: Sendable {
        var ledger: LibraryLedger?
        var months: Set<String> = []
        var moved = false
    }

    private struct Saved: Sendable {
        let library: Opened
        let sessions: SessionIndex?
        let active: ListeningSession?
    }

    private struct LibraryFiles: Sendable {
        let heads: SavedFile<LibraryHeads>
        let old: SavedFile<LibraryIndex>
        let oldBackup: URL
        let changes: SavedFolder<[String: LibraryOperation]>
        let versions: SavedFolder<[String: RevisionHeader]>
    }

    init(folder: URL, backups: URL) {
        func file<Value: Codable & Sendable>(_ name: String) -> SavedFile<Value> {
            SavedFile(url: folder.appendingPathComponent(name),
                      backupURL: backups.appendingPathComponent("History \(name)"), format: .json)
        }
        headsFile = file("Library Heads.json")
        oldLibraryFile = file("Library.json")
        sessionFile = file("Sessions.json")
        activeFile = file("Current Session.json")
        changeChunks = HistoryChunks(directory: folder)
        versionChunks = HistoryChunks(directory: folder)
        revisionChunks = HistoryChunks(directory: folder)
        sessionChunks = HistoryChunks(directory: folder)
        itemChunks = HistoryChunks(directory: folder)
        let library = LibraryFiles(heads: headsFile, old: oldLibraryFile,
                                   oldBackup: backups.appendingPathComponent("History Library.json"),
                                   changes: changeChunks.folder, versions: versionChunks.folder)
        let sessions = sessionFile
        let active = activeFile
        loading = Task { [weak self] in
            let saved = await Work.background(.utility) {
                Saved(library: await Self.openLibrary(library), sessions: sessions.value, active: active.value)
            }
            self?.land(saved)
        }
    }

    nonisolated private static func openLibrary(_ files: LibraryFiles) async -> Opened {
        var months = Set(files.changes.names().compactMap { month(of: $0, kinds: ["Changes", "Versions", "Revisions"]) })
        if let saved = files.heads.value {
            guard saved.schema <= HistorySchema.version else { return Opened(months: months) }
            var ledger = LibraryLedger(heads: saved)
            var moved = false
            if let newest = months.max(), let contents = read(newest, files) {
                moved = ledger.absorb(newest, operations: Array(contents.operations.values), versions: Array(contents.versions.values))
            }
            return Opened(ledger: ledger, months: months, moved: moved)
        }
        if let old = files.old.value {
            guard old.schema <= HistorySchema.version else { return Opened(months: months) }
            let split = LibraryLedger.split(old)
            for (month, contents) in split.months {
                files.changes.revise(changesFile(month)) { saved in (saved ?? [:]).merging(contents.operations) { kept, _ in kept } }
                files.versions.revise(versionsFile(month)) { saved in (saved ?? [:]).merging(contents.versions) { kept, _ in kept } }
                months.insert(month)
            }
            let heads = files.heads
            Work.io.write { heads.save(split.heads) }
            await Work.io.flush()
            files.old.remove()
            try? FileManager.default.removeItem(at: files.oldBackup)
            return Opened(ledger: LibraryLedger(heads: split.heads), months: months)
        }
        let found = Set(files.changes.names().compactMap { month(of: $0, kinds: ["Changes", "Versions"]) })
        guard !found.isEmpty else { return Opened(ledger: LibraryLedger(), months: months) }
        var contents: [String: LibraryMonth] = [:]
        for month in found {
            contents[month] = read(month, files)
        }
        return Opened(ledger: LibraryLedger.recovered(contents), months: months, moved: true)
    }

    nonisolated private static func read(_ month: String, _ files: LibraryFiles) -> LibraryMonth? {
        func value<Entry>(_ read: SavedFolder<[String: Entry]>.Read) -> [String: Entry]? {
            switch read {
            case .found(let saved): saved
            case .missing: [:]
            case .unreadable, .unreachable: nil
            }
        }
        guard let operations = value(files.changes.read(changesFile(month))),
              let versions = value(files.versions.read(versionsFile(month))) else { return nil }
        return LibraryMonth(operations: operations, versions: versions)
    }

    nonisolated private static func month(of name: String, kinds: [String]) -> String? {
        for kind in kinds where name.hasPrefix("\(kind) ") && name.hasSuffix(".json") {
            return String(name.dropFirst(kind.count + 1).dropLast(".json".count))
        }
        return nil
    }

    func loaded() async {
        await loading?.value
    }

    var activeSession: ListeningSession? { landedActive }

    private func land(_ saved: Saved) {
        knownMonths = saved.library.months
        if let opened = saved.library.ledger {
            ledger = opened
            if saved.library.moved { saveHeads() }
        } else {
            libraryIsNewer = true
        }
        if let index = saved.sessions {
            sessionsAreNewer = index.schema > HistorySchema.version
            if !sessionsAreNewer { sessions = index.sessions }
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

    nonisolated private static func revisionFile(_ chunk: String) -> String { "Revisions \(chunk).json" }
    nonisolated private static func changesFile(_ chunk: String) -> String { "Changes \(chunk).json" }
    nonisolated private static func versionsFile(_ chunk: String) -> String { "Versions \(chunk).json" }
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
        guard !libraryIsNewer else { return }
        register(changes.flatMap { change in
            let before = change.before?.items ?? []
            let after = change.after?.items ?? []
            let diff = PlaylistDiff(from: before.map(\.id), to: after.map(\.id))
            let byID = Dictionary((before + after).map { ($0.id, $0) }, uniquingKeysWith: { _, newer in newer })
            return (diff.removed + diff.added).compactMap { byID[$0] }
        })
        let inputs = changes.map { change in
            PlaylistChangeInput(playlistID: change.id,
                                before: forceBaseline ? nil : state(of: change.before),
                                after: state(of: change.after))
        }
        let chunk = Self.chunk(date)
        guard let recorded = ledger.record(kind, changes: inputs, at: date, chunk: chunk, id: id,
                                           undoes: undoes, restoredFrom: restoredFrom, label: label) else { return }
        revisionChunks.update(Self.revisionFile(chunk),
                              Dictionary(recorded.items.map { ($0.key.uuidString, Optional($0.value)) }) { $1 })
        versionChunks.update(Self.versionsFile(chunk),
                             Dictionary(recorded.headers.map { ($0.id.uuidString, Optional($0)) }) { $1 })
        changeChunks.update(Self.changesFile(chunk), [recorded.operation.id.uuidString: recorded.operation])
        knownMonths.insert(chunk)
        saveHeads()
        if offerUndo { undoOffer = UndoOffer(id: recorded.operation.id, text: OperationText.describe(recorded.operation), at: date) }
        revision += 1
    }

    private func saveHeads() {
        let heads = ledger.saved
        let file = headsFile
        Work.io.write { file.save(heads) }
    }

    private func loadMonth(_ month: String) async {
        guard !libraryIsNewer, !ledger.hasLoaded(month) else { return }
        if let running = monthLoads[month] {
            await running.value
            return
        }
        let started = generation
        let task = Task { [self] in
            let operations = Task { await changeChunks.load(Self.changesFile(month)) }
            let versions = await versionChunks.load(Self.versionsFile(month))
            let loaded = await operations.value
            guard started == generation, changeChunks.peek(Self.changesFile(month)) != nil,
                  versionChunks.peek(Self.versionsFile(month)) != nil else { return }
            if ledger.absorb(month, operations: Array(loaded.values), versions: Array(versions.values)) { saveHeads() }
        }
        monthLoads[month] = task
        await task.value
        if monthLoads[month] == task { monthLoads[month] = nil }
    }

    private func loadAllMonths() async -> Bool {
        for month in knownMonths.sorted(by: >) { await loadMonth(month) }
        return knownMonths.allSatisfy(ledger.hasLoaded)
    }

    var hasOlderChanges: Bool {
        guard let changesFrom else { return true }
        return knownMonths.contains { $0 < changesFrom }
    }

    func loadChanges(atLeast count: Int) async {
        await loaded()
        while true {
            if let changesFrom, ledger.changes(since: changesFrom).count >= count { break }
            let older = knownMonths.filter { month in changesFrom.map { month < $0 } ?? true }
            guard let next = older.max() else { break }
            await loadMonth(next)
            guard ledger.hasLoaded(next) else { break }
            changesFrom = next
        }
        if changesFrom == nil { changesFrom = Self.chunk(Date()) }
    }

    func loadVersions(of playlistID: UUID) async {
        await loaded()
        if let head = ledger.head(of: playlistID) { await loadMonth(head.chunk) }
        while case .needs(let month) = ledger.walkToFirst(of: playlistID) {
            await loadMonth(month)
            guard ledger.hasLoaded(month) else { return }
        }
    }

    func findOperation(_ id: UUID, near month: String? = nil) async -> LibraryOperation? {
        await loaded()
        if let found = ledger.operation(id) { return found }
        for candidate in [month].compactMap({ $0 }) + knownMonths.sorted(by: >) where !ledger.hasLoaded(candidate) {
            await loadMonth(candidate)
            if let found = ledger.operation(id) { return found }
        }
        return nil
    }

    func findHeader(_ id: UUID, near month: String? = nil) async -> RevisionHeader? {
        await loaded()
        if let found = ledger.header(id) { return found }
        for candidate in [month].compactMap({ $0 }) + knownMonths.sorted(by: >) where !ledger.hasLoaded(candidate) {
            await loadMonth(candidate)
            if let found = ledger.header(id) { return found }
        }
        return nil
    }

    private func loadRevisionChunks(_ chunks: Set<String>) async {
        await revisionChunks.load(Set(chunks.map(Self.revisionFile)))
    }

    func rebuild(_ revisionID: UUID, near month: String? = nil) async -> LibraryLedger.Rebuilt {
        guard await findHeader(revisionID, near: month) != nil else { return .unreadable }
        var walk = ledger.walkToBase(revisionID)
        while case .needs(let needed) = walk {
            await loadMonth(needed)
            guard ledger.hasLoaded(needed) else { return .unreadable }
            walk = ledger.walkToBase(revisionID)
        }
        guard case .complete(let chain) = walk else { return .unreadable }
        await loadRevisionChunks(Set(chain.map(\.chunk)))
        var payloads: [UUID: RevisionItems] = [:]
        for header in chain {
            payloads[header.id] = revisionChunks.peek(Self.revisionFile(header.chunk))?[header.id.uuidString]
        }
        return ledger.rebuild(revisionID) { payloads[$0] }
    }

    func register(_ items: [MediaItem]) {
        var buckets: [Int: [String: MediaItem?]] = [:]
        for item in items {
            buckets[HistoryHash.bucket(item.id, of: Self.itemBuckets), default: [:]][item.id] = item
        }
        for (bucket, changes) in buckets {
            itemChunks.update(Self.itemFile(bucket), changes)
        }
    }

    func items(_ ids: [String]) async -> [String: MediaItem] {
        await itemChunks.load(Set(ids.map { Self.itemFile(HistoryHash.bucket($0, of: Self.itemBuckets)) }))
        var found: [String: MediaItem] = [:]
        for id in ids {
            if let live = LibraryState.shared.song(id) {
                found[id] = live
            } else if let kept = itemChunks.peek(Self.itemFile(HistoryHash.bucket(id, of: Self.itemBuckets)))?[id] {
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
        guard let operation = await findOperation(operationID) else { return .failed("This change is no longer in your history.") }
        guard ledger.undoneBy(operationID) == nil else { return .nothing("This change was already undone.") }
        var targets: [(UUID, PlaylistState?)] = []
        var conflicts: [String] = []
        for revisionID in operation.revisions {
            guard let header = ledger.header(revisionID) else { continue }
            let after = await stateOrNil(revisionID)
            var before = Loaded.value(nil)
            if let parent = header.parent { before = await stateOrNil(parent, near: header.parentChunk) }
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
        guard let header = await findHeader(revisionID) else { return .failed("This version is no longer in your history.") }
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

    private func stateOrNil(_ revisionID: UUID, near month: String? = nil) async -> Loaded {
        switch await rebuild(revisionID, near: month) {
        case .state(let state): .value(state)
        case .deleted: .value(nil)
        case .unreadable: .failed
        }
    }

    func addSnapshot(named name: String, playlist: UUID, revision revisionID: UUID? = nil) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !libraryIsNewer, !trimmed.isEmpty, let target = revisionID.flatMap(ledger.header) ?? ledger.head(of: playlist),
              target.playlistID == playlist, !target.isDeleted else { return }
        ledger.addSnapshot(NamedSnapshot(id: UUID(), playlistID: playlist, revision: target.id, name: trimmed, at: Date()))
        saveHeads()
        revision += 1
    }

    func renameSnapshot(_ id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !libraryIsNewer, !trimmed.isEmpty else { return }
        ledger.renameSnapshot(id, to: trimmed)
        saveHeads()
        revision += 1
    }

    func removeSnapshot(_ id: UUID) {
        guard !libraryIsNewer else { return }
        ledger.removeSnapshot(id)
        saveHeads()
        revision += 1
    }

    func erasePlaylistHistory(_ playlistID: UUID) {
        guard !libraryIsNewer else { return }
        undoOffer = nil
        Task {
            guard await loadAllMonths() else { return }
            let gone = ledger.forget(playlist: playlistID)
            for (chunk, revisions) in Dictionary(grouping: gone.revisions, by: \.chunk) {
                revisionChunks.update(Self.revisionFile(chunk), Dictionary(revisions.map { ($0.id.uuidString, RevisionItems?.none) }) { $1 })
                versionChunks.update(Self.versionsFile(chunk), Dictionary(revisions.map { ($0.id.uuidString, RevisionHeader?.none) }) { $1 })
            }
            for (chunk, operations) in gone.operations {
                changeChunks.update(Self.changesFile(chunk), Dictionary(operations.map { ($0.uuidString, LibraryOperation?.none) }) { $1 })
            }
            saveHeads()
            if let current = PlaylistStore.shared.playlist(playlistID) { baseline([current]) }
            revision += 1
            await pruneItems()
        }
    }

    func eraseLibraryHistory() {
        guard !libraryIsNewer else { return }
        generation += 1
        monthLoads = [:]
        for month in knownMonths {
            revisionChunks.remove(Self.revisionFile(month))
            versionChunks.remove(Self.versionsFile(month))
            changeChunks.remove(Self.changesFile(month))
        }
        knownMonths = []
        changesFrom = nil
        ledger = LibraryLedger()
        saveHeads()
        undoOffer = nil
        revision += 1
        baseline(PlaylistStore.shared.playlists)
        Task { await pruneItems() }
    }

    func pruneItems() async {
        await loaded()
        guard !libraryIsNewer, !sessionsAreNewer else { return }
        let revisionFiles = Set(knownMonths.map(Self.revisionFile))
        let sessionFiles = Set(sessions.map { Self.sessionFile($0.chunk) })
        let itemFiles = Set((0..<Self.itemBuckets).map(Self.itemFile))
        await revisionChunks.load(revisionFiles)
        await sessionChunks.load(sessionFiles)
        await itemChunks.load(itemFiles)
        guard revisionFiles.allSatisfy({ revisionChunks.peek($0) != nil }),
              sessionFiles.allSatisfy({ sessionChunks.peek($0) != nil }) else { return }
        let playlistIDs = PlaylistStore.shared.playlists.flatMap { $0.items.map(\.id) }
        let revisions = revisionFiles.flatMap { (revisionChunks.peek($0) ?? [:]).values }
        let kept = sessions.compactMap { sessionChunks.peek(Self.sessionFile($0.chunk))?[$0.id.uuidString] } + [landedActive].compactMap { $0 }
        let keep = await Work.background(.utility) {
            var keep = Set(playlistIDs)
            for session in kept { keep.formUnion(session.queue + session.listOrder + session.playedIDs) }
            for payload in revisions {
                keep.formUnion(payload.full ?? [])
                keep.formUnion(payload.delta?.inserted.map(\.id) ?? [])
            }
            return keep
        }
        for file in itemFiles {
            let table = itemChunks.peek(file) ?? [:]
            let trimmed = table.filter { keep.contains($0.key) }
            if trimmed.count != table.count { itemChunks.replace(file, with: trimmed) }
        }
    }

    func commit(_ session: ListeningSession) {
        whenLoaded { [self] in
            guard !sessionsAreNewer, SessionTracker.keeps(session) else { return }
            let chunk = Self.chunk(session.startedAt)
            sessionChunks.update(Self.sessionFile(chunk), [session.id.uuidString: session])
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

    func session(_ id: UUID) async -> ListeningSession? {
        await loaded()
        if landedActive?.id == id { return landedActive }
        guard let header = sessions.first(where: { $0.id == id }) else { return nil }
        return await sessionChunks.load(Self.sessionFile(header.chunk))[id.uuidString]
    }

    func deleteSession(_ id: UUID) {
        guard !sessionsAreNewer, let header = sessions.first(where: { $0.id == id }) else { return }
        sessionChunks.update(Self.sessionFile(header.chunk), [id.uuidString: ListeningSession?.none])
        sessions.removeAll { $0.id == id }
        for index in sessions.indices where sessions[index].parent == id {
            sessions[index].parent = nil
        }
        sessionFile.save(SessionIndex(sessions: sessions))
        revision += 1
    }

    func eraseSessions() {
        guard !sessionsAreNewer else { return }
        for chunk in Set(sessions.map(\.chunk)) { sessionChunks.remove(Self.sessionFile(chunk)) }
        sessions = []
        sessionFile.save(SessionIndex())
        revision += 1
        Task { await pruneItems() }
    }
}

extension PlayHistoryEntry: ListenedPlay {
    var listenedArtist: String { item.libraryArtist }
}
