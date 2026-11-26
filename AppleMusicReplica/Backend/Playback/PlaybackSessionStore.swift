import Foundation

struct SavedPlaybackSession: Codable {
    var track: MediaItem
    var queue: [MediaItem]
    var queuePosition: Int
    var elapsed: TimeInterval
    var queueDuration: TimeInterval?
    var shuffled = false
    var listOrder: [MediaItem] = []

    init(track: MediaItem, queue: [MediaItem], queuePosition: Int,
         elapsed: TimeInterval, queueDuration: TimeInterval?, shuffled: Bool = false,
         listOrder: [MediaItem] = []) {
        self.track = track
        self.queue = queue
        self.queuePosition = queuePosition
        self.elapsed = elapsed
        self.queueDuration = queueDuration
        self.shuffled = shuffled
        self.listOrder = listOrder
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.track = try c.decode(MediaItem.self, forKey: .track)
        self.queue = try c.decodeIfPresent([MediaItem].self, forKey: .queue) ?? [track]
        self.queuePosition = try c.decodeIfPresent(Int.self, forKey: .queuePosition) ?? 0
        self.elapsed = try c.decodeIfPresent(TimeInterval.self, forKey: .elapsed) ?? 0
        self.queueDuration = try c.decodeIfPresent(TimeInterval.self, forKey: .queueDuration)
        self.shuffled = try c.decodeIfPresent(Bool.self, forKey: .shuffled) ?? false
        self.listOrder = try c.decodeIfPresent([MediaItem].self, forKey: .listOrder) ?? []
    }

    func rebasedToCurrentContainer() -> SavedPlaybackSession {
        let documents = DatabaseStore.folder.path
        var session = self
        session.track = DatabaseStore.rebasedToDocuments(track, documents: documents)
        session.queue = queue.map { DatabaseStore.rebasedToDocuments($0, documents: documents) }
        session.listOrder = listOrder.map { DatabaseStore.rebasedToDocuments($0, documents: documents) }
        return session
    }
}

@MainActor
final class PlaybackSessionStore {
    static let shared = PlaybackSessionStore()

    private let legacyDefaultsKey = "AMRLastPlaybackSession"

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
        guard let data = defaults.data(forKey: legacyDefaultsKey),
              let session = try? JSONDecoder().decode(SavedPlaybackSession.self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(legacyDefaultsKey, "Playback Session.json", ok: false)
            #endif
            return nil
        }
        #if DEBUG
        SavedMoveLog.log(legacyDefaultsKey, "Playback Session.json", ok: true)
        #endif
        sessionFile.save(session)
        defaults.removeObject(forKey: legacyDefaultsKey)
        return session.rebasedToCurrentContainer()
    }

    func clear() {
        sessionFile.remove()
        defaults.removeObject(forKey: legacyDefaultsKey)
    }
}
