import Foundation

var failures = 0
var checks = 0

func check(_ condition: @autoclosure () -> Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !condition() {
        failures += 1
        print("FAIL line \(line): \(what)")
    }
}

func ids(_ prefix: String, _ count: Int) -> [String] {
    (0..<count).map { "\(prefix)\($0)" }
}

struct Disk {
    var items: [UUID: RevisionItems] = [:]
    var months: [String: LibraryMonth] = [:]
    var old = LibraryIndex()

    mutating func keep(_ recorded: LibraryLedger.Recorded?) {
        guard let recorded, let month = recorded.headers.first?.chunk else { return }
        for (id, payload) in recorded.items { items[id] = payload }
        months[month, default: LibraryMonth()].operations[recorded.operation.id.uuidString] = recorded.operation
        for header in recorded.headers {
            months[month, default: LibraryMonth()].versions[header.id.uuidString] = header
            var plain = header
            plain.parentChunk = nil
            old.revisions.append(plain)
        }
        old.operations.append(recorded.operation)
    }

    mutating func forget(_ gone: LibraryLedger.Forgotten) {
        for header in gone.revisions {
            items[header.id] = nil
            months[header.chunk]?.versions[header.id.uuidString] = nil
        }
        for (month, operations) in gone.operations {
            for id in operations { months[month]?.operations[id.uuidString] = nil }
        }
        let revisions = Set(gone.revisions.map(\.id))
        let playlists = Set(gone.revisions.map(\.playlistID))
        let operations = Set(gone.operations.values.joined())
        old.revisions.removeAll { revisions.contains($0.id) }
        old.operations.removeAll { operations.contains($0.id) }
        old.snapshots.removeAll { playlists.contains($0.playlistID) }
    }

    func load(_ month: String, into ledger: inout LibraryLedger) {
        let contents = months[month] ?? LibraryMonth()
        ledger.absorb(month, operations: Array(contents.operations.values), versions: Array(contents.versions.values))
    }

    func loadAll(into ledger: inout LibraryLedger) {
        for month in months.keys.sorted(by: >) { load(month, into: &ledger) }
    }

    func reach(_ id: UUID, in ledger: inout LibraryLedger) -> [String] {
        var loaded: [String] = []
        while case .needs(let month) = ledger.walkToBase(id) {
            load(month, into: &ledger)
            loaded.append(month)
        }
        return loaded
    }

    func reachFirst(of playlist: UUID, in ledger: inout LibraryLedger) -> [String] {
        var loaded: [String] = []
        while case .needs(let month) = ledger.walkToFirst(of: playlist) {
            load(month, into: &ledger)
            loaded.append(month)
        }
        return loaded
    }
}

func differences(_ live: LibraryLedger, _ other: LibraryLedger, _ disk: Disk, snapshots: Bool = true) -> [String] {
    var found: [String] = []
    let operations = disk.old.operations.map(\.id)
    let revisions = disk.old.revisions.map(\.id)
    let playlists = Set(disk.old.revisions.map(\.playlistID))
    for id in operations {
        if live.operation(id) != other.operation(id) { found.append("operation \(id)") }
        if live.month(of: id) != other.month(of: id) { found.append("month of \(id)") }
        if live.undoLink(id) != other.undoLink(id) || live.undoneBy(id) != other.undoneBy(id) { found.append("undo of \(id)") }
    }
    for id in revisions {
        if live.header(id) != other.header(id) { found.append("header \(id)") }
        if live.chain(of: id) != other.chain(of: id) { found.append("chain \(id)") }
    }
    for id in playlists {
        if live.head(of: id) != other.head(of: id) { found.append("head \(id)") }
        if live.lastLive(of: id) != other.lastLive(of: id) { found.append("last live \(id)") }
        if live.revisions(of: id) != other.revisions(of: id) { found.append("revisions \(id)") }
        if live.walkToFirst(of: id) != other.walkToFirst(of: id) { found.append("walk \(id)") }
        if snapshots, live.snapshots(of: id) != other.snapshots(of: id) { found.append("snapshots \(id)") }
    }
    if live.changes.map(\.id) != other.changes.map(\.id) { found.append("changes") }
    if live.deletedPlaylists != other.deletedPlaylists { found.append("deleted playlists") }
    var liveSaved = live.saved
    var otherSaved = other.saved
    if !snapshots {
        liveSaved.snapshots = []
        otherSaved.snapshots = []
    }
    if liveSaved != otherSaved { found.append("saved heads") }
    return found
}

let start = Date(timeIntervalSince1970: 1_800_000_000)
func at(_ minutes: Double) -> Date { start.addingTimeInterval(minutes * 60) }

func state(_ ledger: LibraryLedger, _ disk: Disk, _ revision: UUID) -> PlaylistState? {
    if case .state(let value) = ledger.rebuild(revision, items: { disk.items[$0] }) { return value }
    return nil
}

func headState(_ ledger: LibraryLedger, _ disk: Disk, _ playlist: UUID) -> PlaylistState? {
    ledger.head(of: playlist).flatMap { state(ledger, disk, $0.id) }
}

do {
    let a = ["x", "y", "z"]
    check(HistoryHash.content(a) == HistoryHash.content(["z", "x", "y"]), "content hash ignores order")
    check(HistoryHash.sequence(a) != HistoryHash.sequence(["z", "x", "y"]), "sequence hash follows order")
    check(HistoryHash.content(["x", "x"]) != HistoryHash.content(["x"]), "content hash counts duplicates")
    check(HistoryHash.content([]) != HistoryHash.sequence([]), "content and sequence hashes differ in kind")
    check(HistoryHash.sequence(["ab", "c"]) != HistoryHash.sequence(["a", "bc"]), "sequence hash is unambiguous")
    let old = "local./var/mobile/Containers/Data/Application/AAA/Documents/Artist/Song.flac"
    let moved = "local./var/mobile/Containers/Data/Application/BBB/Documents/Artist/Song.flac"
    check(HistoryHash.sequence([old]) == HistoryHash.sequence([moved]), "hash survives container moves")
    check(!HistoryHash.key(old).contains("Containers"), "keys hide the container path")
    check(HistoryHash.sequence(a).count == 64, "hash is a 64-char hex digest")
    let first = HistoryHash.sequence(ids("s", 50))
    let second = HistoryHash.sequence(ids("s", 50))
    check(first == second, "hash is deterministic")
}

do {
    for (old, new) in [([String](), ["a"]), (["a", "b", "c"], ["c", "a", "b"]), (ids("s", 40), ids("s", 40).reversed()),
                       (["a", "b", "c", "d"], ["a", "d"]), (["a"], [String]()), (["a", "b"], ["b", "x", "a", "y"])] {
        let delta = ItemDelta(from: old, to: new)
        check(delta.applied(to: old) == new, "delta round trip \(old) -> \(new)")
    }
    check(ItemDelta(removed: [5], inserted: []).applied(to: ["a"]) == nil, "bad delta is refused, not applied")
}

do {
    let before = PlaylistState(name: "Mix", items: ["a", "b", "c"])
    let after = PlaylistState(name: "Mix", items: ["a", "b", "c", "d"])
    var current = after
    current.items += ids("later", 10)
    let outcome = PlaylistMerge.reverting(before: before, after: after, current: current)
    check(outcome == .apply(PlaylistState(name: "Mix", items: ["a", "b", "c"] + ids("later", 10))),
          "undoing one addition keeps ten later additions")

    let removedAfter = PlaylistState(name: "Mix", items: ["a", "c"])
    let reAdded = PlaylistMerge.reverting(before: before, after: removedAfter,
                                          current: PlaylistState(name: "Mix", items: ["a", "c", "e"]))
    check(reAdded == .apply(PlaylistState(name: "Mix", items: ["a", "b", "c", "e"])), "undoing a removal puts the song back in place")

    let reordered = PlaylistState(name: "Mix", items: ["c", "a", "b"])
    check(PlaylistMerge.reverting(before: before, after: reordered, current: reordered) == .apply(before), "undo reorder")
    let reorderedLater = PlaylistMerge.reverting(before: before, after: reordered,
                                                 current: PlaylistState(name: "Mix", items: ["c", "a", "b", "n"]))
    check(reorderedLater == .apply(PlaylistState(name: "Mix", items: ["a", "b", "c", "n"])), "undo reorder keeps a later addition")

    let renamed = PlaylistState(name: "New", items: before.items)
    check(PlaylistMerge.reverting(before: before, after: renamed, current: renamed) == .apply(before), "undo rename")
    let renamedAgain = PlaylistState(name: "Newer", items: before.items)
    if case .conflict = PlaylistMerge.reverting(before: before, after: renamed, current: renamedAgain) {} else {
        check(false, "a rename replaced by a later rename is a conflict")
    }

    check(PlaylistMerge.reverting(before: nil, after: before, current: before) == .apply(nil), "undo create when untouched")
    if case .conflict = PlaylistMerge.reverting(before: nil, after: before, current: after) {} else {
        check(false, "undo create of a playlist edited since is refused")
    }
    check(PlaylistMerge.reverting(before: before, after: nil, current: nil) == .apply(before), "undo delete")
    check(PlaylistMerge.reverting(before: before, after: nil, current: before) == .nothing, "undo delete twice does nothing")
    check(PlaylistMerge.reverting(before: before, after: after, current: before) == .nothing, "undo of an already reverted change does nothing")
    if case .conflict = PlaylistMerge.reverting(before: before, after: after, current: nil) {} else {
        check(false, "undo in a deleted playlist is a conflict")
    }

    let empty = PlaylistState(name: "Empty", items: [])
    check(PlaylistMerge.reverting(before: empty, after: PlaylistState(name: "Empty", items: ["a"]),
                                  current: PlaylistState(name: "Empty", items: ["a"])) == .apply(empty), "empty playlist undo")

    check(PlaylistDiff(from: ["a", "b", "c", "d"], to: ["b", "a", "c", "d"]).moved == 1, "one drag is one move")
    check(PlaylistDiff(from: ids("s", 12), to: ids("s", 12).reversed()).moved == 11, "reversal counts moves")
    check(PlaylistDiff(from: ["a", "b"], to: ["a", "b", "c"]).moved == 0, "an addition is not a move")
}

do {
    var ledger = LibraryLedger()
    var disk = Disk()
    let mix = UUID()
    let road = UUID()
    let chunk = "2027-01"
    let base = PlaylistState(name: "Mix", items: ids("s", 5))
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: mix, before: nil, after: base)], at: at(0), chunk: chunk))
    check(headState(ledger, disk, mix) == base, "created playlist rebuilds")

    let thirty = PlaylistState(name: "Mix", items: base.items + ids("bulk", 30))
    let bulk = ledger.record(.add, changes: [PlaylistChangeInput(playlistID: mix, before: base, after: thirty)], at: at(1), chunk: chunk)
    disk.keep(bulk)
    check(bulk?.headers.count == 1, "adding 30 songs is one revision")
    check(bulk.map { OperationText.describe($0.operation) } == "Added 30 songs to “Mix”", "bulk add text")
    check(bulk?.items.values.first?.delta != nil, "bulk add stores a delta")

    check(ledger.record(.add, changes: [PlaylistChangeInput(playlistID: mix, before: thirty, after: thirty)], at: at(2), chunk: chunk) == nil,
          "a change that changes nothing records nothing")

    let roadBase = PlaylistState(name: "Road", items: ["r1"])
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: road, before: nil, after: roadBase)], at: at(3), chunk: chunk))
    let moved = Array(thirty.items.prefix(3))
    let mixAfter = PlaylistState(name: "Mix", items: Array(thirty.items.dropFirst(3)))
    let roadAfter = PlaylistState(name: "Road", items: roadBase.items + moved)
    let move = ledger.record(.move, changes: [PlaylistChangeInput(playlistID: mix, before: thirty, after: mixAfter),
                                              PlaylistChangeInput(playlistID: road, before: roadBase, after: roadAfter)],
                             at: at(4), chunk: chunk)
    disk.keep(move)
    check(move?.headers.count == 2 && move?.operation.playlists.count == 2, "a move is one operation over two playlists")
    check(move.map { OperationText.describe($0.operation) } == "Moved 3 songs to “Road”", "move text")

    guard let move else { fatalError() }
    var undo: [PlaylistChangeInput] = []
    for header in move.headers {
        guard let after = state(ledger, disk, header.id), let parent = header.parent else { continue }
        let before = state(ledger, disk, parent)
        let current = headState(ledger, disk, header.playlistID)
        if case .apply(let next) = PlaylistMerge.reverting(before: before, after: after, current: current) {
            undo.append(PlaylistChangeInput(playlistID: header.playlistID, before: current, after: next))
        }
    }
    let undid = ledger.record(.undo, changes: undo, at: at(5), chunk: chunk, undoes: move.operation.id)
    disk.keep(undid)
    check(headState(ledger, disk, mix) == thirty && headState(ledger, disk, road) == roadBase, "undoing a move restores both playlists")
    check(ledger.undoneBy(move.operation.id) == undid?.operation.id, "the move is marked undone")
    check(undid.map { OperationText.describe($0.operation) } == "Undid a move in “Road”", "undo text")
    check(ledger.record(.undo, changes: undo, at: at(6), chunk: chunk, id: undid!.operation.id) == nil, "recording the same operation twice is a no-op")

    let firstRevision = ledger.revisions(of: mix).last!
    let restoreTo = state(ledger, disk, firstRevision.id)
    let restored = ledger.record(.restore, changes: [PlaylistChangeInput(playlistID: mix, before: thirty, after: restoreTo)],
                                 at: at(7), chunk: chunk, restoredFrom: firstRevision.id, label: "Original rotation")
    disk.keep(restored)
    check(headState(ledger, disk, mix) == base, "restoring an old revision")
    check(ledger.revisions(of: mix).count == 5, "restoring keeps every later revision")
    check(ledger.record(.restore, changes: [PlaylistChangeInput(playlistID: mix, before: base, after: base)], at: at(8), chunk: chunk) == nil,
          "restoring the current revision records nothing")

    let renamed = PlaylistState(name: "December", items: base.items)
    disk.keep(ledger.record(.rename, changes: [PlaylistChangeInput(playlistID: mix, before: base, after: renamed)], at: at(9), chunk: chunk))
    check(ledger.changes.first.map(OperationText.describe) == "Renamed “Mix” to “December”", "rename text")

    disk.keep(ledger.record(.delete, changes: [PlaylistChangeInput(playlistID: mix, before: renamed, after: nil)], at: at(10), chunk: chunk))
    check(ledger.head(of: mix)?.isDeleted == true, "deleting leaves a tombstone")
    check(ledger.deletedPlaylists.map(\.playlistID) == [mix], "deleted playlists are listed")
    if case .deleted = ledger.rebuild(ledger.head(of: mix)!.id, items: { disk.items[$0] }) {} else { check(false, "tombstone rebuilds as deleted") }
    disk.keep(ledger.record(.undo, changes: [PlaylistChangeInput(playlistID: mix, before: nil, after: renamed)], at: at(11), chunk: chunk))
    check(headState(ledger, disk, mix) == renamed, "a deleted playlist comes back with its songs")

    let snapshot = NamedSnapshot(id: UUID(), playlistID: mix, revision: firstRevision.id, name: "Original rotation", at: at(12))
    ledger.addSnapshot(snapshot)
    check(ledger.snapshots(of: mix).first?.revision == firstRevision.id, "a named snapshot points at an existing revision")
    ledger.addSnapshot(NamedSnapshot(id: UUID(), playlistID: mix, revision: UUID(), name: "Ghost", at: at(12)))
    check(ledger.snapshots(of: mix).count == 1, "a snapshot of a missing revision is refused")

    let encoded = try! JSONEncoder().encode(ledger.saved)
    var reopened = LibraryLedger(heads: try! JSONDecoder().decode(LibraryHeads.self, from: encoded))
    check(reopened.saved == ledger.saved, "the launch file survives a relaunch")
    check(reopened.undoneBy(move.operation.id) != nil, "undo marks survive a relaunch without reading a month")
    disk.loadAll(into: &reopened)
    check(headState(reopened, disk, mix) == renamed && headState(reopened, disk, road) == roadBase, "state survives a relaunch")
    check(differences(ledger, reopened, disk).isEmpty, "a relaunched ledger answers like the live one")

    var damaged = disk
    damaged.items[ledger.head(of: road)!.id] = RevisionItems(delta: ItemDelta(removed: [99], inserted: []))
    if case .unreadable = ledger.rebuild(ledger.head(of: road)!.id, items: { damaged.items[$0] }) {} else {
        check(false, "a damaged record is reported, not used")
    }
    damaged.items[ledger.head(of: road)!.id] = RevisionItems(full: ["wrong"])
    if case .unreadable = ledger.rebuild(ledger.head(of: road)!.id, items: { damaged.items[$0] }) {} else {
        check(false, "a record that does not match its hash is reported")
    }

    let forgotten = ledger.forget(playlist: road)
    check(!forgotten.revisions.isEmpty && ledger.head(of: road) == nil && ledger.revisions(of: road).isEmpty,
          "erasing a playlist's history leaves nothing")
    check(forgotten.operations.values.joined().contains(move.operation.id) && ledger.operation(move.operation.id) == nil,
          "erasing a playlist's history takes out the changes that touched it")
    check(ledger.undoneBy(move.operation.id) == nil, "erasing a playlist's history takes out its undo marks")
    check(ledger.head(of: mix) != nil && headState(ledger, disk, mix) == renamed, "the other playlist keeps its history")
}

do {
    var ledger = LibraryLedger()
    var disk = Disk()
    let big = UUID()
    var current = PlaylistState(name: "Big", items: ids("song", 5000))
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: big, before: nil, after: current)], at: at(0), chunk: "a"))
    let started = Date()
    for step in 1...2000 {
        var next = current
        switch step % 4 {
        case 0: next.items.append("new\(step)")
        case 1: next.items.removeFirst()
        case 2: next.items.swapAt(10, 4000)
        default: next.name = "Big \(step)"
        }
        disk.keep(ledger.record(.edit, changes: [PlaylistChangeInput(playlistID: big, before: current, after: next)],
                                at: at(Double(step)), chunk: "c\(step / 500)"))
        current = next
    }
    let elapsed = Date().timeIntervalSince(started)
    check(ledger.revisions(of: big).count == 2001, "2000 revisions recorded")
    check(headState(ledger, disk, big) == current, "head of a 5000-song playlist after 2000 edits rebuilds")
    let middle = ledger.revisions(of: big)[777]
    check(state(ledger, disk, middle.id)?.items.count == middle.count, "an old revision rebuilds")
    check(ledger.chain(of: middle.id)!.count <= LibraryLedger.snapshotEvery, "rebuilding walks at most one snapshot interval")
    let fulls = disk.items.values.filter { $0.full != nil }.count
    let payload = try! JSONEncoder().encode(disk.items.map { $0.value })
    let launch = try! JSONEncoder().encode(ledger.saved)
    let monthBytes = disk.months.values.reduce(0) { total, month in
        total + (try! JSONEncoder().encode(month.operations)).count + (try! JSONEncoder().encode(month.versions)).count
    }
    print("storage: 2001 revisions of a 5000-song playlist -> payload \(payload.count / 1024) KB (\(fulls) full snapshots), launch file \(launch.count) bytes, month files \(monthBytes / 1024) KB, recorded in \(Int(elapsed * 1000)) ms")
    check(launch.count < 2048, "the launch file stays small however long the history")
    let naive = 2001 * (try! JSONEncoder().encode(current.items)).count
    print("storage: full copy per revision would be \(naive / 1024) KB")
    check(payload.count < naive / 10, "deltas keep storage under a tenth of full copies")
}

do {
    let queue = ids("q", 10)
    var tracker = SessionTracker()
    func snap(_ position: Int, playing: Bool, queue: [String] = queue, elapsed: TimeInterval = 0, shuffled: Bool = false) -> PlayerSnapshot {
        PlayerSnapshot(queue: queue, listOrder: shuffled ? ids("q", 10) : [], position: position, elapsed: elapsed,
                       shuffled: shuffled, repeatMode: .off, isPlaying: playing,
                       origin: SessionOrigin(kind: .album, id: nil, name: "Album"))
    }
    check(tracker.observe(snap(0, playing: false), at: at(0)) == nil && tracker.active == nil, "a paused player starts no session")
    _ = tracker.observe(snap(0, playing: true), at: at(0))
    let id = tracker.active?.id
    _ = tracker.observe(snap(0, playing: true), at: at(1))
    _ = tracker.observe(snap(1, playing: true), at: at(2))
    _ = tracker.observe(snap(1, playing: false, elapsed: 30), at: at(3))
    check(tracker.observe(snap(1, playing: true, elapsed: 30), at: at(13)) == nil, "a 10 minute pause keeps the session")
    check(tracker.active?.id == id, "same session after a pause")
    check(abs((tracker.active?.heard ?? 0) - 180) < 0.1, "paused time is not heard time")
    check(tracker.active?.plays.map(\.id) == ["q0", "q1"], "played songs in order")
    check(tracker.active?.edits == 0, "playing is not editing the queue")
    _ = tracker.observe(snap(3, playing: true, queue: queue + ["extra"]), at: at(14))
    check(tracker.active?.edits == 1, "a queue edit is counted")
    check(tracker.active?.plays.map(\.id) == ["q0", "q1", "q3"], "skips are recorded")
    _ = tracker.observe(snap(3, playing: false, queue: queue + ["extra"]), at: at(15))
    let closed = tracker.observe(snap(3, playing: true, queue: queue + ["extra"]), at: at(60))
    check(closed?.id == id, "a long break closes the session")
    check(closed?.endedAt == at(15), "the closed session ends when playing stopped")
    check(tracker.active?.parent == id, "picking the same queue back up later is a continuation")

    var crossing = SessionTracker()
    let night = Calendar(identifier: .gregorian).date(from: DateComponents(timeZone: TimeZone(identifier: "UTC"), year: 2027, month: 3, day: 1, hour: 23, minute: 30))!
    _ = crossing.observe(snap(0, playing: true), at: night)
    for minute in 1...60 { _ = crossing.observe(snap(minute / 5, playing: true), at: night.addingTimeInterval(Double(minute) * 60)) }
    var utc = Calendar(identifier: .gregorian)
    utc.timeZone = TimeZone(identifier: "UTC")!
    let header = SessionHeader(crossing.close()!, chunk: "x")
    check(SessionCalendar.activeDays([header], calendar: utc).count == 1, "a session crossing midnight belongs to one day")
    check(SessionCalendar.title(SessionHeader(ListeningSession(id: UUID(), startedAt: night, endedAt: night), chunk: "x"), calendar: utc) == "Late Night Session",
          "untitled sessions are named by time of day")

    var short = SessionTracker()
    _ = short.observe(snap(0, playing: true), at: at(0))
    check(short.replaceQueue(at: at(0.2)) == nil, "a session of a few seconds is not kept")
    _ = short.observe(snap(0, playing: true), at: at(1))
    let replaced = short.replaceQueue(at: at(3))
    check(replaced != nil && short.active == nil, "a new queue closes the session")

    var resumed = SessionTracker()
    _ = resumed.observe(snap(0, playing: true), at: at(0))
    let original = resumed.active!.id
    _ = resumed.observe(snap(0, playing: true), at: at(5))
    let abandoned = resumed.continueFrom(UUID(), at: at(6))
    check(abandoned?.id == original, "restoring an old session saves the current one first")
    _ = resumed.observe(snap(4, playing: true, shuffled: true), at: at(6))
    check(resumed.active?.parent != nil && resumed.active?.parent != original, "the restored playback is a continuation of the chosen session")
    check(resumed.active?.listOrder == ids("q", 10), "shuffle keeps its list order")

    let relaunched = SessionTracker(active: resumed.active)
    var after = relaunched
    _ = after.observe(snap(4, playing: true, shuffled: true), at: at(8))
    check(after.active?.id == resumed.active?.id, "a relaunch within the break picks the session back up")

    var headers: [SessionHeader] = []
    for n in 0..<3000 {
        let begin = at(Double(n) * 90)
        var session = ListeningSession(id: UUID(), startedAt: begin, endedAt: begin.addingTimeInterval(3000))
        session.queue = ids("t\(n % 40)-", 300)
        session.plays = (0..<12).map { SessionPlay(id: "t\(n % 40)-\($0)", at: begin, heard: 200) }
        session.heard = 2400
        headers.append(SessionHeader(session, chunk: SessionCalendar.chunk(for: begin)))
    }
    let byDay = SessionCalendar.byDay(headers, calendar: utc)
    check(byDay.reduce(0) { $0 + $1.sessions.count } == 3000, "3000 sessions group by day")
    let indexBytes = try! JSONEncoder().encode(SessionIndex(sessions: headers)).count
    print("storage: 3000 session headers -> \(indexBytes / 1024) KB index")
    var parent = headers[0]
    parent.parent = nil
    var child = headers[1]
    child.parent = parent.id
    var grandchild = headers[2]
    grandchild.parent = child.id
    check(SessionCalendar.ancestry(of: grandchild, in: [parent, child, grandchild]).map(\.id) == [child.id, parent.id], "ancestry")
    check(SessionCalendar.continuations(of: parent.id, in: [parent, child, grandchild]).map(\.id) == [child.id], "continuations")
    var loop = headers[3]
    loop.parent = loop.id
    check(SessionCalendar.ancestry(of: loop, in: [loop]).isEmpty, "a self-referencing record does not loop")
}

do {
    func op(_ kind: LibraryOperation.Kind, _ summary: OperationSummary, undone: LibraryOperation.Kind? = nil) -> LibraryOperation {
        LibraryOperation(id: UUID(), kind: kind, at: Date(), revisions: [], playlists: [], summary: summary, undoneKind: undone)
    }
    check(OperationText.action(op(.move, OperationSummary(playlist: "Road Trip", otherPlaylist: "Gym", added: 3))) == "3 songs moved from “Gym”", "short move line")
    check(OperationText.action(op(.add, OperationSummary(playlist: "Mix", added: 1))) == "Added 1 song", "short add line")
    check(OperationText.action(op(.undo, OperationSummary(playlist: "Gym"), undone: .remove)) == "Undid a removal", "short undo line")
    check(OperationText.action(op(.undo, OperationSummary(playlist: "Gym", added: 2), undone: .remove)) == "Put back 2 songs", "undo of a removal says what came back")
    check(OperationText.undoneNote(.remove) == "Songs put back", "undone removal note")
    check(OperationText.counts(OperationSummary(playlist: "Mix", added: 30, removed: 2)) == "+30 −2", "counts")
    check(OperationText.counts(OperationSummary(playlist: "Mix")) == nil, "no counts for a rename")
}

do {
    let then = PlaylistState(name: "Gym", items: ["a", "b", "c", "d"])
    let now = PlaylistState(name: "Gym", items: ["a", "c", "e", "f"])
    let compared = VersionComparison(version: then, now: now)
    check(compared.comesBack == ["b", "d"], "restore brings back songs only the version has")
    check(compared.leaves == ["e", "f"], "restore takes out songs only the playlist now has")
    check(!compared.reordered, "shared songs in the same order are not a reorder")
    check(compared.effect == "Restoring brings back 2 songs and takes out 2 songs.", "restore effect line")
    let moved = VersionComparison(version: PlaylistState(name: "Mix", items: ["a", "b"]), now: PlaylistState(name: "Mix 2", items: ["b", "a"]))
    check(moved.reordered && moved.renamed && moved.comesBack.isEmpty, "order and name changes are seen")
    check(moved.effect == "Restoring puts the songs back in this order and names it “Mix” again.", "order and name effect line")
    let same = VersionComparison(version: then, now: then)
    check(same.isSame, "a version equal to now changes nothing")
    let twice = VersionComparison(version: PlaylistState(name: "Mix", items: ["a", "a"]), now: PlaylistState(name: "Mix", items: []))
    check(twice.comesBack == ["a"], "a song kept twice is listed once")
}

do {
    let diff = PlaylistDiff(from: ["a", "b", "c", "d"], to: ["c", "x", "a", "y"])
    check(diff.added == ["x", "y"], "added songs follow the new order")
    check(diff.removed == ["b", "d"], "removed songs follow the old order")
    check(diff.reordered && diff.moved == 1, "a kept song that changed place is one move")
    check(!PlaylistDiff(from: ["a", "b"], to: ["a", "x", "b"]).reordered, "an addition alone is not a reorder")
    check(PlaylistDiff(from: ["a"], to: ["a"]).isEmpty, "the same list changes nothing")

    let twice = PlaylistDiff(from: ["a", "a", "b"], to: ["b", "c", "c", "b"])
    check(twice.added == ["c"], "a song listed twice is added once")
    check(twice.removed == ["a"], "a song listed twice is removed once")
    check(twice.moved == 0 && !twice.reordered, "a repeat of a kept song is not a move")
    check(PlaylistDiff(from: ["a", "b", "a"], to: ["b", "a"]).moved == 1, "a song counts at its first place")

    let first = PlaylistState(name: "Mix", items: ["a", "b"])
    check(PlaylistDiff(.baseline, before: nil, after: first) == .none, "starting history adds nothing")
    check(PlaylistDiff(.baseline, before: PlaylistState(name: "Mix", items: ["z"]), after: first) == .none,
          "a fresh start of history adds and removes nothing")
    check(PlaylistDiff(.create, before: nil, after: first).added == ["a", "b"], "creating a playlist adds its songs")
    check(PlaylistDiff(.delete, before: first, after: nil).removed == ["a", "b"], "deleting a playlist removes its songs")

    let mix = UUID()
    let before = PlaylistState(name: "Mix", items: ["a", "b", "b"])
    let after = PlaylistState(name: "Mix", items: ["a", "c", "c", "d"])
    let change = PlaylistChangeInput(playlistID: mix, before: before, after: after)
    let summary = LibraryLedger.summary(.edit, [change], label: nil)
    let shared = PlaylistDiff(.edit, before: before, after: after)
    check(summary.added == shared.added.count && summary.removed == shared.removed.count && summary.moved == shared.moved,
          "the change list and the change page count the same songs")
    check(summary.added == 2 && summary.removed == 1, "repeated songs count once in a change")
    check(LibraryLedger.summary(.baseline, [PlaylistChangeInput(playlistID: mix, before: nil, after: after)], label: nil).added == 0,
          "starting history is not counted as added songs")

    let version = PlaylistState(name: "Mix", items: ["a", "a", "e"])
    let compared = VersionComparison(version: version, now: after)
    check(compared.restoring == PlaylistDiff(from: after.items, to: version.items), "restore is the change from now to the version")
    check(compared.comesBack == ["e"] && compared.leaves == ["c", "d"], "restore lists each song once")
}

do {
    var ledger = LibraryLedger()
    var disk = Disk()
    let gym = UUID()
    let road = UUID()
    let old = UUID()
    let months = ["2027-01", "2027-02", "2027-03", "2027-04"]
    var gymState = PlaylistState(name: "Gym", items: ids("g", 4))
    var roadState = PlaylistState(name: "Road", items: ids("r", 3))
    let oldState = PlaylistState(name: "Old", items: ["o1", "o2"])
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: gym, before: nil, after: gymState)], at: at(0), chunk: months[0]))
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: road, before: nil, after: roadState)], at: at(1), chunk: months[0]))
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: old, before: nil, after: oldState)], at: at(2), chunk: months[0]))
    let firstGym = ledger.head(of: gym)!
    var removal: LibraryOperation?
    for step in 0..<40 {
        let month = months[1 + step / 15]
        var next = gymState
        next.items.append("n\(step)")
        disk.keep(ledger.record(.add, changes: [PlaylistChangeInput(playlistID: gym, before: gymState, after: next)],
                                at: at(10 + Double(step)), chunk: month))
        gymState = next
        if step == 5 {
            let fewer = PlaylistState(name: "Road", items: Array(roadState.items.dropFirst()))
            let recorded = ledger.record(.remove, changes: [PlaylistChangeInput(playlistID: road, before: roadState, after: fewer)],
                                         at: at(10.5 + Double(step)), chunk: month)
            disk.keep(recorded)
            removal = recorded?.operation
            roadState = fewer
        }
        if step == 20 {
            disk.keep(ledger.record(.delete, changes: [PlaylistChangeInput(playlistID: old, before: oldState, after: nil)],
                                    at: at(10.5 + Double(step)), chunk: month))
        }
    }
    let putBack = PlaylistState(name: "Road", items: ids("r", 3))
    let undo = ledger.record(.undo, changes: [PlaylistChangeInput(playlistID: road, before: roadState, after: putBack)],
                             at: at(60), chunk: months[3], undoes: removal?.id)
    disk.keep(undo)
    roadState = putBack
    let named = NamedSnapshot(id: UUID(), playlistID: gym, revision: firstGym.id, name: "Start", at: at(61))
    ledger.addSnapshot(named)
    disk.old.snapshots.append(named)

    let launch = try! JSONEncoder().encode(ledger.saved)
    let monthBytes = disk.months.values.reduce(0) { $0 + (try! JSONEncoder().encode($1.operations)).count + (try! JSONEncoder().encode($1.versions)).count }
    check(launch.count * 5 < monthBytes, "the launch file is a small part of the history")
    check(Set(disk.months.keys) == Set(months), "changes are kept in the month they were made")

    var lazy = LibraryLedger(heads: try! JSONDecoder().decode(LibraryHeads.self, from: launch))
    check(lazy.months.isEmpty, "launch reads no month")
    check(lazy.head(of: gym) == ledger.head(of: gym) && lazy.head(of: road) == ledger.head(of: road), "launch knows every playlist's latest version")
    check(lazy.deletedPlaylists == ledger.deletedPlaylists && lazy.lastLive(of: old)?.name == "Old", "launch knows deleted playlists and their last name")
    check(lazy.undoneBy(removal!.id) == undo?.operation.id && lazy.undoLink(removal!.id)?.at == at(60), "launch knows what was undone and when")
    check(lazy.snapshots(of: gym).map(\.name) == ["Start"], "launch knows named versions")
    check(lazy.changes.isEmpty && lazy.revisions(of: gym).count == 1, "launch holds no older changes or versions")

    let reached = disk.reach(lazy.head(of: gym)!.id, in: &lazy)
    check(reached == [months[3]], "rebuilding the latest version reads only the month of its nearest full copy")
    check(headState(lazy, disk, gym) == gymState, "the latest version rebuilds after loading one month")
    check(lazy.changes(since: months[3]).allSatisfy { lazy.month(of: $0.id) == months[3] }, "changes since a month leave older months out")
    check(lazy.changes(since: months[3]).first?.id == undo?.operation.id, "the newest change comes first")

    let walked = disk.reachFirst(of: gym, in: &lazy)
    check(walked == [months[2], months[1], months[0]], "a playlist's full version list reads its older months newest first")
    check(lazy.revisions(of: gym) == ledger.revisions(of: gym) && lazy.revisions(of: gym).count == 41, "the full version list matches")
    check(state(lazy, disk, firstGym.id) == PlaylistState(name: "Gym", items: ids("g", 4)), "the first version rebuilds")

    disk.loadAll(into: &lazy)
    check(differences(ledger, lazy, disk).isEmpty, "a ledger read back from its files answers every lookup like the live one")
    check(headState(lazy, disk, road) == roadState, "undo survives the split")

    let split = LibraryLedger.split(disk.old)
    check(split.heads == ledger.saved, "an old single index splits into the same launch file")
    check(split.months == disk.months, "an old single index splits into the same month files")
    var migrated = LibraryLedger(heads: split.heads)
    for (month, contents) in split.months {
        migrated.absorb(month, operations: Array(contents.operations.values), versions: Array(contents.versions.values))
    }
    check(differences(ledger, migrated, disk).isEmpty, "a migrated history answers like the live one")

    let recovered = LibraryLedger.recovered(disk.months)
    check(differences(ledger, recovered, disk, snapshots: false).isEmpty, "a lost launch file is rebuilt from the month files")

    var trail = ledger
    var next = gymState
    next.items.append("late")
    let late = trail.record(.add, changes: [PlaylistChangeInput(playlistID: gym, before: gymState, after: next)], at: at(70), chunk: months[3])
    var behind = disk
    behind.keep(late)
    var lagging = LibraryLedger(heads: ledger.saved)
    var moved = false
    for month in months.reversed() {
        let contents = behind.months[month] ?? LibraryMonth()
        moved = lagging.absorb(month, operations: Array(contents.operations.values), versions: Array(contents.versions.values)) || moved
    }
    check(moved && lagging.head(of: gym)?.id == late?.headers.first?.id, "a change saved in its month but not yet in the launch file is picked up")
    check(lagging.head(of: road) == ledger.head(of: road), "picking up a late change leaves other playlists alone")

    var erased = lazy
    let gone = erased.forget(playlist: gym)
    check(gone.revisions.count == 41 && Set(gone.operations.keys) == Set(months), "erasing a playlist's history finds it in every month")
    var after = disk
    after.forget(gone)
    var reread = LibraryLedger(heads: erased.saved)
    after.loadAll(into: &reread)
    check(reread.revisions(of: gym).isEmpty && reread.snapshots(of: gym).isEmpty && reread.head(of: road) == ledger.head(of: road),
          "an erased playlist stays erased after a relaunch")
}

struct Mixer: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

do {
    var failedSeeds: [UInt64] = []
    var counted = 0
    for seed in UInt64(1)...24 {
        var random = Mixer(state: seed)
        var ledger = LibraryLedger()
        var disk = Disk()
        var live: [UUID: PlaylistState] = [:]
        var everyPlaylist: [UUID] = []
        var undoable: [LibraryOperation] = []
        let months = ["2027-01", "2027-02", "2027-03", "2027-04", "2027-05"]
        var song = 0
        var monthIndex = 0
        func fresh(_ count: Int) -> [String] {
            defer { song += count }
            return (song..<(song + count)).map { "s\($0)" }
        }
        for step in 0..<150 {
            if monthIndex < months.count - 1, Int.random(in: 0..<20, using: &random) == 0 { monthIndex += 1 }
            let month = months[monthIndex]
            let when = at(Double(step))
            let open = live.keys.sorted { $0.uuidString < $1.uuidString }
            let pick = open.isEmpty ? nil : open[Int.random(in: 0..<open.count, using: &random)]
            var recorded: LibraryLedger.Recorded?
            switch Int.random(in: 0..<12, using: &random) {
            case 0 where live.count < 5, _ where pick == nil:
                let id = UUID()
                let made = PlaylistState(name: "P\(step)", items: fresh(Int.random(in: 0...6, using: &random)))
                recorded = ledger.record(.create, changes: [PlaylistChangeInput(playlistID: id, before: nil, after: made)], at: when, chunk: month)
                live[id] = made
                everyPlaylist.append(id)
            case 1, 2:
                guard let pick, let before = live[pick] else { break }
                var after = before
                after.items += fresh(Int.random(in: 1...4, using: &random))
                recorded = ledger.record(.add, changes: [PlaylistChangeInput(playlistID: pick, before: before, after: after)], at: when, chunk: month)
                live[pick] = after
            case 3:
                guard let pick, let before = live[pick], !before.items.isEmpty else { break }
                var after = before
                after.items.remove(at: Int.random(in: 0..<before.items.count, using: &random))
                recorded = ledger.record(.remove, changes: [PlaylistChangeInput(playlistID: pick, before: before, after: after)], at: when, chunk: month)
                live[pick] = after
            case 4:
                guard let pick, let before = live[pick] else { break }
                var after = before
                after.items.shuffle(using: &random)
                recorded = ledger.record(.reorder, changes: [PlaylistChangeInput(playlistID: pick, before: before, after: after)], at: when, chunk: month)
                live[pick] = after
            case 5:
                guard let pick, let before = live[pick] else { break }
                let after = PlaylistState(name: "\(before.name)'", items: before.items)
                recorded = ledger.record(.rename, changes: [PlaylistChangeInput(playlistID: pick, before: before, after: after)], at: when, chunk: month)
                live[pick] = after
            case 6:
                guard let pick, let before = live[pick] else { break }
                recorded = ledger.record(.delete, changes: [PlaylistChangeInput(playlistID: pick, before: before, after: nil)], at: when, chunk: month)
                live[pick] = nil
            case 7:
                guard open.count >= 2, let from = pick, let source = live[from], !source.items.isEmpty else { break }
                guard let to = open.first(where: { $0 != from }), let target = live[to] else { break }
                let moving = Array(source.items.prefix(2))
                let left = PlaylistState(name: source.name, items: Array(source.items.dropFirst(moving.count)))
                let got = PlaylistState(name: target.name, items: target.items + moving)
                recorded = ledger.record(.move, changes: [PlaylistChangeInput(playlistID: from, before: source, after: left),
                                                          PlaylistChangeInput(playlistID: to, before: target, after: got)],
                                         at: when, chunk: month)
                live[from] = left
                live[to] = got
            case 8, 9:
                guard let target = undoable.popLast(), ledger.undoneBy(target.id) == nil else { break }
                var changes: [PlaylistChangeInput] = []
                for revisionID in target.revisions {
                    guard let header = ledger.header(revisionID) else { continue }
                    let after = state(ledger, disk, revisionID)
                    let before = header.parent.flatMap { state(ledger, disk, $0) }
                    let current = live[header.playlistID]
                    if case .apply(let next) = PlaylistMerge.reverting(before: before, after: after, current: current) {
                        changes.append(PlaylistChangeInput(playlistID: header.playlistID, before: current, after: next))
                    }
                }
                recorded = ledger.record(.undo, changes: changes, at: when, chunk: month, undoes: target.id)
                if recorded != nil {
                    for change in changes {
                        live[change.playlistID] = change.after
                        if change.after != nil, !everyPlaylist.contains(change.playlistID) { everyPlaylist.append(change.playlistID) }
                    }
                }
            case 10:
                guard let pick, let head = ledger.revisions(of: pick).randomElement(using: &random), !head.isDeleted else { break }
                let named = NamedSnapshot(id: UUID(), playlistID: pick, revision: head.id, name: "N\(step)", at: when)
                ledger.addSnapshot(named)
                disk.old.snapshots.append(named)
            default:
                guard step % 5 == 0, let pick = everyPlaylist.randomElement(using: &random) else { break }
                let gone = ledger.forget(playlist: pick)
                disk.forget(gone)
                undoable.removeAll { $0.playlists.contains(pick) }
                if let current = live[pick] {
                    recorded = ledger.record(.baseline, changes: [PlaylistChangeInput(playlistID: pick, before: nil, after: current)],
                                             at: when, chunk: month)
                }
            }
            disk.keep(recorded)
            if let operation = recorded?.operation, operation.kind != .baseline { undoable.append(operation) }
        }
        counted += disk.old.operations.count
        var reread = LibraryLedger(heads: ledger.saved)
        var lazy = reread
        disk.loadAll(into: &reread)
        var problems = differences(ledger, reread, disk)
        for id in disk.old.revisions.map(\.id) where state(ledger, disk, id) != state(reread, disk, id) {
            problems.append("state \(id)")
        }
        for id in everyPlaylist {
            _ = disk.reachFirst(of: id, in: &lazy)
            if lazy.revisions(of: id) != ledger.revisions(of: id) { problems.append("lazy versions \(id)") }
            if live[id] != nil, headState(lazy, disk, id) != live[id] { problems.append("lazy head \(id)") }
        }
        problems += differences(ledger, LibraryLedger.recovered(disk.months), disk, snapshots: false).map { "recovered \($0)" }
        let split = LibraryLedger.split(disk.old)
        var migrated = LibraryLedger(heads: split.heads)
        for (month, contents) in split.months {
            migrated.absorb(month, operations: Array(contents.operations.values), versions: Array(contents.versions.values))
        }
        problems += differences(ledger, migrated, disk).map { "migrated \($0)" }
        if !problems.isEmpty {
            failedSeeds.append(seed)
            print("seed \(seed): \(problems.prefix(5))")
        }
    }
    check(failedSeeds.isEmpty, "random histories read back from their files answer like the live ledger (\(counted) changes)")
}

do {
    var ledger = LibraryLedger()
    var disk = Disk()
    let gym = UUID()
    let road = UUID()
    let gymState = PlaylistState(name: "Gym", items: ["a", "b", "c"])
    let roadState = PlaylistState(name: "Road", items: ["r"])
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: gym, before: nil, after: gymState)], at: at(0), chunk: "2027-01"))
    disk.keep(ledger.record(.create, changes: [PlaylistChangeInput(playlistID: road, before: nil, after: roadState)], at: at(1), chunk: "2027-01"))
    let gymAfter = PlaylistState(name: "Gym", items: ["c"])
    let roadAfter = PlaylistState(name: "Road", items: ["r", "a", "b"])
    let move = ledger.record(.move, changes: [PlaylistChangeInput(playlistID: gym, before: gymState, after: gymAfter),
                                              PlaylistChangeInput(playlistID: road, before: roadState, after: roadAfter)],
                             at: at(2), chunk: "2027-02")
    disk.keep(move)
    disk.keep(ledger.record(.delete, changes: [PlaylistChangeInput(playlistID: gym, before: gymAfter, after: nil)], at: at(3), chunk: "2027-02"))
    let undo = ledger.record(.undo, changes: [PlaylistChangeInput(playlistID: road, before: roadAfter, after: roadState)],
                             at: at(4), chunk: "2027-03", undoes: move?.operation.id)
    disk.keep(undo)
    check(undo?.operation.playlists == [road], "an undo can touch only one side of a move")
    disk.forget(ledger.forget(playlist: gym))
    check(ledger.undoneBy(move!.operation.id) == undo?.operation.id, "erasing one side of a move keeps the other side's undo mark")
    var reread = LibraryLedger(heads: ledger.saved)
    disk.loadAll(into: &reread)
    check(differences(ledger, reread, disk).isEmpty, "a half-erased move reads back like the live ledger")
    check(differences(ledger, LibraryLedger.recovered(disk.months), disk, snapshots: false).isEmpty,
          "a half-erased move is rebuilt from the month files like the live ledger")

    var single = LibraryLedger(heads: ledger.saved)
    for month in ["2027-03", "2027-02", "2027-01"] { disk.load(month, into: &single) }
    check(single.changes.map(\.id) == ledger.changes.map(\.id), "months read newest first, one change each, keep the changes in order")
}

struct Heard: ListenedPlay {
    let listenedArtist: String
    let playedAt: Date
    let heardSeconds: TimeInterval
}

do {
    func session(_ start: Double, _ minutes: Double, heard: TimeInterval) -> SessionHeader {
        var made = ListeningSession(id: UUID(), startedAt: at(start), endedAt: at(start + minutes))
        made.heard = heard
        return SessionHeader(made, chunk: SessionCalendar.chunk(for: at(start)))
    }
    let morning = session(0, 30, heard: 1200)
    let noon = session(120, 60, heard: 3000)
    var later = session(300, 20, heard: 600)
    later.parent = morning.id
    var orphan = session(400, 10, heard: 300)
    orphan.parent = UUID()
    let headers = [morning, noon, later, orphan]
    let plays = [Heard(listenedArtist: "Queen", playedAt: at(5), heardSeconds: 200),
                 Heard(listenedArtist: "queen", playedAt: at(10), heardSeconds: 100),
                 Heard(listenedArtist: "ABBA", playedAt: at(15), heardSeconds: 50),
                 Heard(listenedArtist: "Queen", playedAt: at(130), heardSeconds: 300),
                 Heard(listenedArtist: "ABBA", playedAt: at(183), heardSeconds: 20),
                 Heard(listenedArtist: "ABBA", playedAt: at(190), heardSeconds: 40),
                 Heard(listenedArtist: "Bach", playedAt: at(305), heardSeconds: 90),
                 Heard(listenedArtist: "", playedAt: at(306), heardSeconds: 30)]

    check(SessionArtists.seconds(of: "QUEEN", in: headers, entries: plays) == [morning.id: 300, noon.id: 300],
          "an artist's time per session ignores letter case")
    check(SessionArtists.seconds(of: "ABBA", in: headers, entries: plays) == [morning.id: 50, noon.id: 20],
          "a play saved a few minutes after a session ends still counts for it, a later one does not")
    let heardInMorning = SessionArtists.artists(in: morning, entries: plays)
    check(heardInMorning.map(\.name) == ["Queen", "ABBA"] && heardInMorning.map(\.seconds) == [300, 50],
          "a session's artists, most heard first, under the first spelling seen")
    check(SessionArtists.names(plays) == ["ABBA", "Queen", "Bach"], "artist names by plays, then by name, without blanks")

    func listing(_ order: SessionListing.Order, artist: String? = nil, current: SessionHeader? = nil) -> SessionListing {
        let seconds = artist.map { SessionArtists.seconds(of: $0, in: headers, entries: plays) } ?? [:]
        return SessionListing(headers, key: SessionListing.Key(revision: 0, current: current, order: order, artist: artist, seconds: seconds))
    }
    let newest = listing(.newest)
    check(newest.sessions.map(\.id) == [orphan.id, later.id, noon.id, morning.id], "newest sessions first")
    check(newest.days.flatMap(\.sessions).map(\.id) == newest.sessions.map(\.id), "days hold every session in order")
    check(listing(.oldest).sessions.map(\.id) == [morning.id, noon.id, later.id, orphan.id], "oldest sessions first")
    check(listing(.listening).sessions.map(\.id) == [noon.id, morning.id, later.id, orphan.id], "most listened sessions first")
    let queen = listing(.listening, artist: "Queen")
    check(queen.sessions.map(\.id) == [noon.id, morning.id], "an artist filter keeps that artist's sessions, ties newest first")
    check(queen.activeDays == SessionCalendar.activeDays([noon, morning]), "an artist filter marks only that artist's days")
    check(newest.activeDays == SessionCalendar.activeDays(headers), "without a filter every session marks its day")
    check(newest.continued[later.id] == HistoryText.continued(later, parent: morning) && newest.continued[later.id] != nil,
          "a resumed session names the one it came from")
    check(newest.continued[orphan.id] == "Resumed from an earlier session", "a resumed session whose start is gone says so")
    check(newest.continued[morning.id] == nil, "a fresh session is not marked as resumed")
    check(listing(.newest, current: noon).currentID == noon.id, "the session playing now is marked")

    check(HistoryText.duration(59) == "1 min" && HistoryText.duration(5400) == "1 hr 30 min", "durations")
    check(HistoryText.day(Date()) == "Today" && HistoryText.shortDay(Date()) == "today", "today is named")
}

print("history core: \(checks - failures)/\(checks) checks passed")
exit(failures == 0 ? 0 : 1)
