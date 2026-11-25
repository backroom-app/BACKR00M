import Foundation
import Observation

enum WorkKind: Sendable {
    case background
    case later
    case disk

    var slowAfterMilliseconds: Int {
        self == .disk ? 50 : 500
    }
}

struct WorkJob: Identifiable, Sendable {
    let id: UInt64
    let kind: WorkKind
    let name: String?
    let file: StaticString
    let function: StaticString
    let started: Date
    var finished: Date?

    var label: String {
        name ?? WorkLabel.plain(file: "\(file)", function: "\(function)")
    }

    var milliseconds: Int? {
        finished.map { Int(($0.timeIntervalSince(started) * 1000).rounded()) }
    }

    var isSlow: Bool {
        (milliseconds ?? 0) >= kind.slowAfterMilliseconds
    }
}

enum WorkLabel {
    static func plain(file: String, function: String) -> String {
        let name = file.split(separator: "/").last.map(String.init) ?? file
        let base = name.hasSuffix(".swift") ? String(name.dropLast(6)) : name
        let call = function.split(separator: "(").first.map(String.init) ?? function
        switch base {
        case "SavedFile": return "Saving a file"
        case "SavedFolder": return "Saving to a folder"
        case "Store", "StoreDisk": return call.hasPrefix("invalidate") ? "Clearing a cache" : "Saving a cache"
        case "LibraryState": return "Saving library changes"
        case "ArtworkCache": return "Writing the artwork log"
        default: return "\(base): \(call)"
        }
    }
}

final class WorkRecorder: Sendable {
    static let shared = WorkRecorder()

    struct Snapshot: Sendable {
        var running: [WorkJob]
        var finished: [WorkJob]
        var diskWaiting: Int
    }

    private struct State {
        var next: UInt64 = 0
        var running: [UInt64: WorkJob] = [:]
        var finished: [WorkJob] = []
        var diskWaiting = 0
        var watched = false
        var hopPending = false

        mutating func claimHop() -> Bool {
            guard watched, !hopPending else { return false }
            hopPending = true
            return true
        }
    }

    private let state = Locked(State())

    func queued() {
        if state.withLock({ $0.diskWaiting += 1; return $0.claimHop() }) { hop() }
    }

    func start(_ kind: WorkKind, name: String?, file: StaticString, function: StaticString,
               leavesQueue: Bool = false) -> UInt64 {
        let now = Date()
        let (id, needsHop) = state.withLock { state -> (UInt64, Bool) in
            state.next &+= 1
            if leavesQueue { state.diskWaiting = max(0, state.diskWaiting - 1) }
            state.running[state.next] = WorkJob(id: state.next, kind: kind, name: name,
                                                file: file, function: function, started: now)
            return (state.next, state.claimHop())
        }
        if needsHop { hop() }
        return id
    }

    func finish(_ id: UInt64) {
        let now = Date()
        let needsHop = state.withLock { state -> Bool in
            guard var job = state.running.removeValue(forKey: id) else { return false }
            job.finished = now
            state.finished.insert(job, at: 0)
            if state.finished.count > WorkActivity.limit { state.finished.removeLast() }
            return state.claimHop()
        }
        if needsHop { hop() }
    }

    func setWatched(_ watched: Bool) {
        state.withLock { $0.watched = watched }
    }

    func take() -> Snapshot {
        let snapshot = state.withLock { state -> Snapshot in
            state.hopPending = false
            return Snapshot(running: Array(state.running.values), finished: state.finished,
                            diskWaiting: state.diskWaiting)
        }
        var sorted = snapshot
        sorted.running.sort { $0.id < $1.id }
        return sorted
    }

    private func hop() {
        Task { @MainActor in await WorkActivity.shared.publishSoon() }
    }
}

@MainActor
@Observable
final class WorkActivity {
    static let shared = WorkActivity()
    nonisolated static let limit = 50
    nonisolated static let publishEvery: TimeInterval = 0.25

    private(set) var running: [WorkJob] = []
    private(set) var finished: [WorkJob] = []
    private(set) var diskWaiting = 0

    @ObservationIgnored private var lastPublish = Date.distantPast
    @ObservationIgnored private var watchers = 0

    func watch() {
        watchers += 1
        if watchers == 1 { WorkRecorder.shared.setWatched(true) }
        refresh()
    }

    func unwatch() {
        watchers = max(0, watchers - 1)
        if watchers == 0 { WorkRecorder.shared.setWatched(false) }
    }

    func refresh() {
        let snapshot = WorkRecorder.shared.take()
        running = snapshot.running
        finished = snapshot.finished
        diskWaiting = snapshot.diskWaiting
        lastPublish = Date()
    }

    func publishSoon() async {
        let wait = Self.publishEvery - Date().timeIntervalSince(lastPublish)
        if wait > 0 { try? await Task.sleep(for: .seconds(wait)) }
        refresh()
    }
}
