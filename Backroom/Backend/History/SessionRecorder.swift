import Combine
import Foundation

@MainActor
final class SessionRecorder {
    static let shared = SessionRecorder(store: .shared)

    private let store: HistoryStore
    private var tracker: SessionTracker?
    private var waiting: [PlayerSnapshotAt] = []
    private var registeredQueue: [String] = []
    private let origins = Store<OriginKey, SessionOrigin?>(StorePolicy(
        name: "SessionOrigins",
        version: 1,
        memoryLimit: 1,
        isFresh: { _, _ in true },
        persistence: .memory
    ))
    private var playlistWatch: AnyCancellable?
    private var wasPlaying = false
    private var lastClosed: ListeningSession?

    private struct OriginKey: StoreKey {
        let ids: [String]

        var fileName: String { Hashing.sha256Hex(ids.joined(separator: "\n")) }
    }

    private struct PlayerSnapshotAt {
        let snapshot: PlayerSnapshot
        let at: Date
        let items: [MediaItem]
        let replaced: Bool
    }

    init(store: HistoryStore) {
        self.store = store
        playlistWatch = PlaylistStore.shared.shelf.watchChanges { [weak self] _ in
            Work.onMain { [weak self] in self?.origins.invalidateAll() }
        }
        Task { [weak self] in
            await store.loaded()
            self?.start()
        }
    }

    private func start() {
        tracker = SessionTracker(active: store.activeSession)
        let queued = waiting
        waiting = []
        for step in queued { handle(step) }
    }

    func checkpoint(_ player: PlaybackCoordinator) {
        let items = player.queue
        let ids = items.map(\.id)
        let snapshot = PlayerSnapshot(queue: ids, listOrder: player.unshuffledOrder.map(\.id),
                                      position: player.queuePosition, elapsed: player.currentTime,
                                      shuffled: player.isShuffled, repeatMode: Self.repeatMode(player.repeatMode),
                                      isPlaying: player.isPlaying,
                                      origin: origin(of: player.isShuffled ? player.unshuffledOrder : items))
        enqueue(PlayerSnapshotAt(snapshot: snapshot, at: Date(), items: items + player.unshuffledOrder, replaced: false))
        TrailRecorder.shared.heard(playing: player.isPlaying)
    }

    func queueReplaced() {
        enqueue(PlayerSnapshotAt(snapshot: PlayerSnapshot(queue: [], listOrder: [], position: 0, elapsed: 0,
                                                          shuffled: false, repeatMode: .off, isPlaying: false, origin: nil),
                                 at: Date(), items: [], replaced: true))
    }

    private func enqueue(_ step: PlayerSnapshotAt) {
        guard tracker != nil else {
            waiting.append(step)
            return
        }
        handle(step)
    }

    private func handle(_ step: PlayerSnapshotAt) {
        guard var tracker else { return }
        let before = tracker.active?.id
        var ask: (end: Bool, id: UUID)?
        if step.replaced {
            if let closed = tracker.replaceQueue(at: step.at) {
                closedNow(closed)
                if wasPlaying { ask = (true, closed.id) }
            }
            wasPlaying = false
        } else {
            if step.snapshot.queue != registeredQueue {
                store.register(step.items)
                registeredQueue = step.snapshot.queue
            }
            if let closed = tracker.observe(step.snapshot, at: step.at) { closedNow(closed) }
            if let id = tracker.active?.id {
                if id != before { ask = (false, id) } else if wasPlaying, !step.snapshot.isPlaying { ask = (true, id) }
            }
            wasPlaying = step.snapshot.isPlaying
        }
        self.tracker = tracker
        store.saveActive(tracker.active)
        if let ask { SessionPlaceFinder.shared.find(end: ask.end, for: ask.id) }
    }

    private func closedNow(_ session: ListeningSession) {
        store.commit(session)
        lastClosed = session
    }

    func place(_ place: SessionPlace, end: Bool, for id: UUID) {
        if var tracker, tracker.active?.id == id {
            _ = tracker.place(place, end: end, for: id)
            self.tracker = tracker
            store.saveActive(tracker.active)
        } else if var closed = lastClosed, closed.id == id {
            if end { closed.endPlace = place } else { closed.startPlace = place }
            closedNow(closed)
        }
    }

    static func repeatMode(_ mode: PlaybackCoordinator.RepeatMode) -> SessionRepeat {
        switch mode {
        case .off: .off
        case .all: .all
        case .one: .one
        }
    }

    static func repeatMode(_ mode: SessionRepeat) -> PlaybackCoordinator.RepeatMode {
        switch mode {
        case .off: .off
        case .all: .all
        case .one: .one
        }
    }

    private func origin(of list: [MediaItem]) -> SessionOrigin? {
        let key = OriginKey(ids: list.map(\.id))
        if case .fresh(let cached) = origins.cached(key) { return cached }
        let found = Self.origin(of: list, playlists: PlaylistStore.shared.playlists)
        origins.put(found, for: key)
        return found
    }

    static func origin(of list: [MediaItem], playlists: [UserPlaylist]) -> SessionOrigin? {
        guard !list.isEmpty else { return nil }
        let ids = list.map(\.id)
        if let playlist = playlists.first(where: { $0.items.map(\.id) == ids }) {
            return SessionOrigin(kind: .playlist, id: playlist.id.uuidString, name: playlist.name)
        }
        let albums = Set(list.compactMap { MediaItem.nonBlank($0.albumTitle)?.lowercased() })
        if list.count > 1, albums.count == 1, let title = MediaItem.nonBlank(list[0].albumTitle) {
            return SessionOrigin(kind: .album, id: nil, name: title)
        }
        return nil
    }

    struct Restored {
        let message: Notice?
        let started: Bool
    }

    func restore(_ session: ListeningSession, player: PlaybackCoordinator) async -> Restored {
        checkpoint(player)
        let known = await store.items(session.queue + session.listOrder)
        let queue = session.queue.compactMap { known[$0] }
        guard !queue.isEmpty else { return Restored(message: "None of the songs in this session can be found.", started: false) }
        let listOrder = session.listOrder.compactMap { known[$0] }
        let wanted = session.queue.indices.contains(session.position) ? session.queue[session.position] : nil
        var position = wanted.flatMap { id in queue.firstIndex { $0.id == id } } ?? 0
        var elapsed = max(0, session.elapsed)
        let candidates = queue
        let present = await Work.background(.userInitiated) { candidates.map(HistoryStore.isAvailable) }
        if !present[position] {
            position = present[position...].firstIndex(of: true) ?? present.firstIndex(of: true) ?? position
            elapsed = 0
        }
        if let length = SongLength.usable(queue[position].duration), elapsed >= length - 1 { elapsed = 0 }
        guard present[position] else {
            return Restored(message: "The songs in this session are no longer on this device.", started: false)
        }
        if var tracker {
            if let closed = tracker.continueFrom(session.id, at: Date()) {
                closedNow(closed)
                if wasPlaying { SessionPlaceFinder.shared.find(end: true, for: closed.id) }
            }
            wasPlaying = false
            self.tracker = tracker
            store.saveActive(nil)
        }
        let missing = session.queue.count - queue.count
        do {
            try await player.resume(queue: queue, position: position, listOrder: listOrder, shuffled: session.shuffled,
                                    repeatMode: Self.repeatMode(session.repeatMode), startAt: elapsed)
        } catch {
            player.reportPlayFailure(error, for: queue[position])
            return Restored(message: nil, started: false)
        }
        let unavailable = present.filter { !$0 }.count + missing
        guard unavailable > 0 else { return Restored(message: nil, started: true) }
        return Restored(message: "\(OperationText.songCount(unavailable)) from this session are unavailable.", started: true)
    }
}
