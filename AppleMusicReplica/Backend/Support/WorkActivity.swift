import Foundation
import Observation

enum ActivityKind: Sendable {
    case scan, cache, artwork, saving, library, lyrics
}

enum ActivitySubject: Hashable, Sendable {
    case text(String)
    case url(URL)
    case artwork(String)

    var text: String {
        switch self {
        case .text(let text):
            return text
        case .url(let url):
            return url.lastPathComponent
        case .artwork(let path):
            let name = (path as NSString).lastPathComponent
            if let disc = name.range(of: " - Disc ") { return String(name[..<disc.lowerBound]) }
            return (name as NSString).deletingPathExtension
        }
    }
}

struct ActivityItem: Sendable {
    struct Key: Hashable, Sendable {
        let kind: ActivityKind
        let tag: String
        let subject: ActivitySubject
    }

    let key: Key
    var detail: String?
    var count = 1
    var time: Date

    func title(running: Bool) -> String {
        let name = key.subject.text
        switch key.kind {
        case .scan: return (running ? "Scanning " : "Scanned ") + name
        case .cache: return "Loading \(key.tag): \(name)"
        case .artwork: return "Artwork: " + name
        case .saving: return "Saving " + name
        case .library: return name.isEmpty ? "Library: \(key.tag)" : "Library: \(key.tag) \(name)"
        case .lyrics: return "Lyrics: " + name
        }
    }
}

struct ActivityScan: Sendable, Equatable {
    var folder: String?
    var album: String?
    var albumSongs = 0
    var done = 0
    var total = 0
    var started = Date()
}

enum Activity {
    static let limit = 50
    static let publishEvery: TimeInterval = 0.25

    struct Snapshot: Sendable {
        var running: [ActivityItem]
        var recent: [ActivityItem]
        var scan: ActivityScan?
        var scanFinished: Date?
    }

    private struct State {
        var next: UInt64 = 0
        var running: [UInt64: ActivityItem] = [:]
        var recent: [ActivityItem] = []
        var scan: ActivityScan?
        var scanFinished: Date?
        var watched = false
        var hopPending = false

        mutating func claimHop() -> Bool {
            guard watched, !hopPending else { return false }
            hopPending = true
            return true
        }

        mutating func record(_ item: ActivityItem) {
            if let index = recent.firstIndex(where: { $0.key == item.key }) {
                var folded = recent.remove(at: index)
                folded.count += item.count
                folded.time = item.time
                folded.detail = item.detail
                recent.insert(folded, at: 0)
            } else {
                recent.insert(item, at: 0)
                if recent.count > Activity.limit { recent.removeLast() }
            }
        }

        mutating func closeAlbum() {
            guard let scan, let album = scan.folder else { return }
            let songs = scan.albumSongs
            record(ActivityItem(key: .init(kind: .scan, tag: "", subject: .text(scan.album ?? album)),
                                detail: songs == 1 ? "1 song" : "\(songs) songs", time: Date()))
        }
    }

    private static let state = Locked(State())

    @discardableResult
    static func begin(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject) -> UInt64 {
        let item = ActivityItem(key: .init(kind: kind, tag: tag, subject: subject), time: Date())
        let (token, hop) = state.withLock { state -> (UInt64, Bool) in
            state.next &+= 1
            state.running[state.next] = item
            return (state.next, state.claimHop())
        }
        if hop { publish() }
        return token
    }

    static func end(_ token: UInt64, detail: String? = nil) {
        let now = Date()
        let hop = state.withLock { state -> Bool in
            guard var item = state.running.removeValue(forKey: token) else { return false }
            item.time = now
            item.detail = detail
            state.record(item)
            return state.claimHop()
        }
        if hop { publish() }
    }

    static func note(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject, detail: String? = nil) {
        let item = ActivityItem(key: .init(kind: kind, tag: tag, subject: subject), detail: detail, time: Date())
        if state.withLock({ $0.record(item); return $0.claimHop() }) { publish() }
    }

    static func during<T>(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject,
                          _ body: () throws -> T) rethrows -> T {
        let token = begin(kind, tag, subject)
        defer { end(token) }
        return try body()
    }

    static func scanStarted() {
        if state.withLock({ $0.scan = ActivityScan(); return $0.claimHop() }) { publish() }
    }

    static func scanPlanned(total: Int) {
        if state.withLock({ $0.scan?.total = total; return $0.claimHop() }) { publish() }
    }

    static func scanned(_ path: String) {
        let folder = (path as NSString).deletingLastPathComponent
        let hop = state.withLock { state -> Bool in
            guard state.scan != nil else { return false }
            if state.scan?.folder != folder {
                state.closeAlbum()
                state.scan?.folder = folder
                state.scan?.album = (folder as NSString).lastPathComponent
                state.scan?.albumSongs = 0
            }
            state.scan?.albumSongs += 1
            state.scan?.done += 1
            return state.claimHop()
        }
        if hop { publish() }
    }

    static func scanEnded() {
        let now = Date()
        let hop = state.withLock { state -> Bool in
            state.closeAlbum()
            state.scan = nil
            state.scanFinished = now
            return state.claimHop()
        }
        if hop { publish() }
    }

    static func setWatched(_ watched: Bool) {
        state.withLock { $0.watched = watched }
    }

    static func take() -> Snapshot {
        let snapshot = state.withLock { state -> Snapshot in
            state.hopPending = false
            return Snapshot(running: Array(state.running.values), recent: state.recent,
                            scan: state.scan, scanFinished: state.scanFinished)
        }
        var sorted = snapshot
        sorted.running.sort { $0.time < $1.time }
        return sorted
    }

    private static func publish() {
        Task { @MainActor in await ActivityFeed.shared.publishSoon() }
    }
}

struct ActivityRow: Identifiable, Sendable {
    var id: String { title }
    let title: String
    var detail: String?
    var count: Int
    var time: Date
}

struct CacheRow: Identifiable, Sendable {
    var id: String { name }
    let name: String
    let entries: Int
    let hits: Int
    let misses: Int
}

@MainActor
enum CacheBook {
    private struct Entry {
        weak var owner: AnyObject?
        let row: @MainActor () -> CacheRow
    }

    private static var entries: [Entry] = []

    static func add(_ owner: AnyObject, _ row: @escaping @MainActor () -> CacheRow) {
        entries.removeAll { $0.owner == nil }
        entries.append(Entry(owner: owner, row: row))
    }

    static var rows: [CacheRow] {
        entries.filter { $0.owner != nil }.map { $0.row() }
    }
}

@MainActor
@Observable
final class ActivityFeed {
    static let shared = ActivityFeed()

    private(set) var running: [ActivityRow] = []
    private(set) var recent: [ActivityRow] = []
    private(set) var scan: ActivityScan?
    private(set) var scanFinished: Date?
    private(set) var caches: [CacheRow] = []

    @ObservationIgnored private var lastPublish = Date.distantPast
    @ObservationIgnored private var watchers = 0

    func watch() {
        watchers += 1
        if watchers == 1 { Activity.setWatched(true) }
        refresh()
    }

    func unwatch() {
        watchers = max(0, watchers - 1)
        if watchers == 0 { Activity.setWatched(false) }
    }

    func refresh() {
        let snapshot = Activity.take()
        var now = Self.fold(snapshot.running.map { Self.row($0, running: true) })
        if let scan = snapshot.scan {
            let title = scan.album.map { "Scanning \($0)" } ?? "Checking the library folder"
            let detail = scan.total > 0 ? "\(scan.done) of \(scan.total) songs" : nil
            now.insert(ActivityRow(title: title, detail: detail, count: 1, time: scan.started), at: 0)
        }
        running = now
        recent = Self.fold(snapshot.recent.map { Self.row($0, running: false) })
        scan = snapshot.scan
        scanFinished = snapshot.scanFinished
        caches = (CacheBook.rows + [ImageStore.shared.row]).sorted { $0.name < $1.name }
        lastPublish = Date()
    }

    func publishSoon() async {
        let wait = Activity.publishEvery - Date().timeIntervalSince(lastPublish)
        if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
        refresh()
    }

    private static func row(_ item: ActivityItem, running: Bool) -> ActivityRow {
        ActivityRow(title: item.title(running: running), detail: item.detail, count: item.count, time: item.time)
    }

    private static func fold(_ rows: [ActivityRow]) -> [ActivityRow] {
        var folded: [ActivityRow] = []
        var index: [String: Int] = [:]
        for row in rows {
            if let at = index[row.title] {
                folded[at].count += row.count
            } else {
                index[row.title] = folded.count
                folded.append(row)
            }
        }
        return folded
    }
}
