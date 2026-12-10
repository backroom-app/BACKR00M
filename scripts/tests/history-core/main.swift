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
    mutating func keep(_ recorded: LibraryLedger.Recorded?) {
        for (id, payload) in recorded?.items ?? [:] { items[id] = payload }
    }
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

    let encoded = try! JSONEncoder().encode(ledger.index)
    let reopened = LibraryLedger(index: try! JSONDecoder().decode(LibraryIndex.self, from: encoded))
    check(reopened.index == ledger.index, "the index survives a relaunch")
    check(headState(reopened, disk, mix) == renamed && headState(reopened, disk, road) == roadBase, "state survives a relaunch")
    check(reopened.undoneBy(move.operation.id) != nil, "undo marks survive a relaunch")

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
    check(!forgotten.isEmpty && ledger.head(of: road) == nil && ledger.revisions(of: road).isEmpty, "erasing a playlist's history leaves nothing")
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
    let index = try! JSONEncoder().encode(ledger.index)
    print("storage: 2001 revisions of a 5000-song playlist -> payload \(payload.count / 1024) KB (\(fulls) full snapshots), index \(index.count / 1024) KB, recorded in \(Int(elapsed * 1000)) ms")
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

print("history core: \(checks - failures)/\(checks) checks passed")
exit(failures == 0 ? 0 : 1)
