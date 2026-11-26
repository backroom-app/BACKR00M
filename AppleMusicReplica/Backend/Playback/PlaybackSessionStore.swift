import Foundation

struct SavedPlaybackSession: Codable {
    var version = 1
    var track: MediaItem
    var queue: [MediaItem]
    var queuePosition: Int
    var elapsed: TimeInterval
    var queueDuration: TimeInterval?
    var wasPlaying: Bool

    enum CodingKeys: String, CodingKey {
        case version, track, queue, queuePosition, elapsed, queueDuration, wasPlaying
    }

    init(track: MediaItem, queue: [MediaItem], queuePosition: Int,
         elapsed: TimeInterval, queueDuration: TimeInterval?, wasPlaying: Bool) {
        self.version = 1
        self.track = track
        self.queue = queue
        self.queuePosition = queuePosition
        self.elapsed = elapsed
        self.queueDuration = queueDuration
        self.wasPlaying = wasPlaying
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.track = try c.decode(MediaItem.self, forKey: .track)
        self.queue = try c.decodeIfPresent([MediaItem].self, forKey: .queue) ?? [track]
        self.queuePosition = try c.decodeIfPresent(Int.self, forKey: .queuePosition) ?? 0
        self.elapsed = try c.decodeIfPresent(TimeInterval.self, forKey: .elapsed) ?? 0
        self.queueDuration = try c.decodeIfPresent(TimeInterval.self, forKey: .queueDuration)
        self.wasPlaying = try c.decodeIfPresent(Bool.self, forKey: .wasPlaying) ?? false
        self.version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
    }

    func rebasedToCurrentContainer() -> SavedPlaybackSession {
        let documents = DatabaseStore.folder.path
        var session = self
        session.track = DatabaseStore.rebasedToDocuments(track, documents: documents)
        session.queue = queue.map { DatabaseStore.rebasedToDocuments($0, documents: documents) }
        return session
    }
}

@MainActor
final class PlaybackSessionStore {
    static let shared = PlaybackSessionStore()

    private let key = "AMRLastPlaybackSession"

    private static let file = SavedFile<SavedPlaybackSession>("Playback Session.json", format: .json)

    private let sessionFile: SavedFile<SavedPlaybackSession>
    private let defaults: FileDefaults

    init(file: SavedFile<SavedPlaybackSession> = PlaybackSessionStore.file, defaults: FileDefaults = .shared) {
        sessionFile = file
        self.defaults = defaults
    }

    func save(_ session: SavedPlaybackSession) {
        sessionFile.save(session)
    }

    func load() -> SavedPlaybackSession? {
        if let session = sessionFile.value { return session.rebasedToCurrentContainer() }
        let key = key
        let defaults = defaults
        guard let data = defaults.data(forKey: key),
              let session = try? JSONDecoder().decode(SavedPlaybackSession.self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(key, "Playback Session.json", ok: false)
            #endif
            return nil
        }
        #if DEBUG
        SavedMoveLog.log(key, "Playback Session.json", ok: true)
        #endif
        sessionFile.save(session)
        defaults.removeObject(forKey: key)
        return session.rebasedToCurrentContainer()
    }

    func clear() {
        sessionFile.remove()
        let key = key
        let defaults = defaults
        defaults.removeObject(forKey: key)
    }
}
