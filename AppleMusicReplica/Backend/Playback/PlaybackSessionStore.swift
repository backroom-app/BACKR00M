import Foundation

// MARK: - Session restore ("don't lose the song on restart")
//
// The app is an Apple Music replica, and Apple Music's whole behaviour on
// relaunch is: the bar still shows the last track, paused where you left it.
// This file is that behaviour, and nothing more — it persists exactly what
// the app would otherwise lose, and nothing about the engine (no AVPlayer, no
// audio session, no URL), because a URL can be re-resolved and an engine
// cannot be persisted.

/// What was playing when the app last had a chance to remember it.
/// Encoded to UserDefaults as JSON.
struct SavedPlaybackSession: Codable {
    /// Schema version, so a future field addition can't make every existing
    /// blob undecodable (see MediaItem's note on synthesized decoders).
    var version = 1
    var track: MediaItem
    var queue: [MediaItem]
    var queuePosition: Int
    /// Playback position in seconds when it was saved. Clamped to [0, duration]
    /// on restore, because a stale blob can claim a position past the end.
    var elapsed: TimeInterval
    var queueDuration: TimeInterval?
    /// True when the session ended mid-playback. Never honoured verbatim:
    /// the app restores whatever this says as PAUSED (see
    /// PlaybackCoordinator.restoreLastSession), because auto-playing audio
    /// from a cold launch is both surprising and a policy problem.
    var wasPlaying: Bool

    // Explicit Codable (not the synthesised one) so an older blob with a
    // missing key still decodes —
    // instead of throwing, which would silently drop every session.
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

/// The persistence half. Deliberately owns no playback state — only the
/// blob in UserDefaults and the clamping/validation that makes a restore safe.
@MainActor
final class PlaybackSessionStore {
    static let shared = PlaybackSessionStore()

    /// Own key. Nothing else writes it, so a failed read can't be confused
    /// with a different feature's state.
    private let key = "AMRLastPlaybackSession"

    private enum Latest {
        case saved(SavedPlaybackSession)
        case cleared
    }

    private var latest: Latest?

    private init() {}

    /// Write the session. Cheap enough to call on every track change; the
    /// ticker only refreshes `elapsed`, and that is throttled by the caller.
    func save(_ session: SavedPlaybackSession) {
        latest = .saved(session)
        let key = key
        Work.io.write {
            guard let data = try? JSONEncoder().encode(session) else { return }
            FileDefaults.shared.set(data, forKey: key)
        }
    }

    /// Read the session back, or nil if there isn't one / it can't be decoded.
    func load() -> SavedPlaybackSession? {
        switch latest {
        case .saved(let session): return session.rebasedToCurrentContainer()
        case .cleared: return nil
        case nil: break
        }
        guard let data = FileDefaults.shared.data(forKey: key) else { return nil }
        return (try? JSONDecoder().decode(SavedPlaybackSession.self, from: data))?.rebasedToCurrentContainer()
    }

    func clear() {
        latest = .cleared
        let key = key
        Work.io.write { FileDefaults.shared.removeObject(forKey: key) }
    }
}
