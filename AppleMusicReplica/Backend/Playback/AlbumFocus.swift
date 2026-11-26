import Foundation

@MainActor
final class AlbumFocus: ObservableObject {
    static let shared = AlbumFocus()
    static let length: TimeInterval = 60 * 60
    private static let key = "amr.albumFocus.v1"

    struct Lock: Equatable, Identifiable {
        let albumID: String
        let title: String
        let trackIDs: Set<String>
        let endsAt: Date
        var id: String { albumID }

        var endTime: String { endsAt.formatted(date: .omitted, time: .shortened) }
    }

    @Published private(set) var lock: Lock?
    @Published var confirming: LocalAlbum?
    @Published var refused: Lock?

    private var expiry: Task<Void, Never>?

    private init() {
        lock = Self.load()
        scheduleExpiry()
    }

    var active: Lock? {
        guard let lock, lock.endsAt > Date() else { return nil }
        return lock
    }

    func allows(_ item: MediaItem) -> Bool {
        guard let active else { return true }
        return active.trackIDs.contains(item.id)
    }

    func allowed(_ items: [MediaItem]) -> [MediaItem] {
        guard let active else { return items }
        return items.filter { active.trackIDs.contains($0.id) }
    }

    func refuse() {
        guard let active, refused == nil else { return }
        refused = active
    }

    func ask(_ album: LocalAlbum) {
        DispatchQueue.main.async { self.confirming = album }
    }

    func start(_ album: LocalAlbum) {
        let tracks = album.tracks
        guard !tracks.isEmpty else { return }
        lock = Lock(albumID: album.id, title: album.title, trackIDs: Set(tracks.map(\.id)),
                    endsAt: Date().addingTimeInterval(Self.length))
        save()
        scheduleExpiry()
        TouchLog.log("album focus started \(album.id)")
        let player = MusicBackend.shared.player
        if let current = player.currentTrack, let index = tracks.firstIndex(where: { $0.id == current.id }) {
            player.setQueue(tracks, position: index)
        } else {
            if player.isPlaying { player.pause() }
            StartPlayback.album(tracks, shuffled: false)
        }
    }

    private func scheduleExpiry() {
        expiry?.cancel()
        guard let lock else { return }
        let wait = lock.endsAt.timeIntervalSinceNow
        guard wait > 0 else { return end() }
        expiry = Task { [weak self] in
            try? await Task.sleep(for: .seconds(wait))
            guard !Task.isCancelled else { return }
            self?.end()
        }
    }

    private func end() {
        lock = nil
        refused = nil
        FileDefaults.shared.removeObject(forKey: Self.key)
    }

    private func save() {
        guard let lock else { return }
        FileDefaults.shared.set([
            "album": lock.albumID,
            "title": lock.title,
            "tracks": Array(lock.trackIDs),
            "ends": lock.endsAt.timeIntervalSince1970,
        ], forKey: Self.key)
    }

    private static func load() -> Lock? {
        guard let saved = FileDefaults.shared.dictionary(forKey: key),
              let album = saved["album"] as? String,
              let title = saved["title"] as? String,
              let tracks = saved["tracks"] as? [String],
              let ends = saved["ends"] as? Double else { return nil }
        let endsAt = Date(timeIntervalSince1970: ends)
        guard endsAt > Date() else { return nil }
        return Lock(albumID: album, title: title, trackIDs: Set(tracks), endsAt: endsAt)
    }
}
