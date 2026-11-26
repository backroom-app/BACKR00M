import Combine
import Foundation

/// Decides *when* a play becomes a Last.fm scrobble, keeps an offline cache,
/// and flushes it per the Scrobbling 2.0 spec:
/// - `updateNowPlaying` on start (never retried);
/// - a scrobble is earned once the track (> 30 s) has played
///   `min(duration/2, 4 minutes)` — sent immediately when reached;
/// - offline/transient failures are cached (oldest first, ≤ 50 per request)
///   and retried on later launches;
/// - session-key errors stop the queue until the user re-authenticates;
/// - metadata corrections are ignored.
@MainActor
final class ScrobbleService: ObservableObject {
    @Published private(set) var pendingCount = 0
    @Published private(set) var lastError: String?

    private let client: LastFMClient
    private let file: SavedFile<[ScrobbleItem]>
    private var cache: [ScrobbleItem] = []
    private var active: ActivePlay?
    private var isFlushing = false
    private let isSignedIn: @MainActor () -> Bool

    private struct ActivePlay {
        let item: ScrobbleItem
        let threshold: TimeInterval
        var elapsed: TimeInterval = 0
        var submitted = false
    }

    init(client: LastFMClient = LastFMClient(),
         cacheURL: URL? = nil,
         isSignedIn: @escaping @MainActor () -> Bool = { LastFMClient.storedSession() != nil }) {
        self.client = client
        self.isSignedIn = isSignedIn
        file = cacheURL.map { SavedFile(url: $0, backupURL: $0.appendingPathExtension("backup"), format: .json) }
            ?? SavedFile("Scrobble Queue.json", format: .json)
        loadCache()
    }

    var isConfigured: Bool { LastFMSettings.shared.isConfigured }
    var isAuthenticated: Bool { isSignedIn() }
    var username: String? { LastFMClient.storedSession()?.username }


    func playbackStarted(track: MediaItem, at date: Date = Date()) {
        active = nil
        guard !track.source.isCreateTrack else { return }
        guard isConfigured,
              !track.title.isEmpty, !track.artistName.isEmpty,
              let duration = track.duration else { return }
        // Spec: only tracks longer than 30 seconds can ever scrobble.
        guard duration > 30 else { return }

        let item = ScrobbleItem(
            artist: track.artistName,
            track: track.title,
            album: track.albumTitle,
            albumArtist: track.albumArtistName,
            timestamp: date,
            duration: duration
        )
        active = ActivePlay(
            item: item,
            threshold: min(duration / 2, 240) // 50% or 4 min, whichever first
        )
        // "As soon as a user starts listening to a track" — never retried.
        Task {
            do { try await client.updateNowPlaying(item) }
            catch { /* spec: do not retry now-playing */ }
        }
    }

    func playbackProgress(secondsPlayed: TimeInterval) {
        guard var play = active, !play.submitted else { return }
        play.elapsed += secondsPlayed
        active = play
        if play.elapsed >= play.threshold {
            submitScrobble()
        }
    }

    func playbackEnded(completed: Bool) {
        defer { active = nil }
        guard let play = active, !play.submitted else { return }
        if completed && play.elapsed >= play.threshold {
            submitScrobble()
        }
    }


    /// Send cached scrobbles (oldest first) before new ones, ≤ 50 per request.
    func flushCache() async {
        guard !isFlushing else { return }
        isFlushing = true
        defer { isFlushing = false }
        guard isAuthenticated else {
            if !cache.isEmpty {
                cache.removeAll()
                persist()
            }
            return
        }
        guard isConfigured else { return }
        while !cache.isEmpty {
            let batch = Array(cache.prefix(50))
            do {
                let receipt = try await client.scrobble(batch)
                if receipt.ignored > 0 { lastError = "\(receipt.ignored) scrobble(s) ignored by Last.fm" }
                cache.removeFirst(batch.count)
                persist()
            } catch LastFMClient.LastFMError.invalidSession {
                lastError = "Last.fm session expired — sign in again"
                return
            } catch LastFMClient.LastFMError.retryable {
                return
            } catch is URLError {
                return
            } catch {
                lastError = "Dropped \(batch.count) rejected scrobble(s)"
                cache.removeFirst(batch.count)
                persist()
            }
        }
        lastError = nil
    }

    func dropPending(artist: String) {
        cache.removeAll { $0.artist == artist }
        persist()
    }


    private func submitScrobble() {
        guard var play = active else { return }
        play.submitted = true
        active = play
        let item = play.item
        Task {
            do {
                _ = try await client.scrobble([item])
            } catch LastFMClient.LastFMError.invalidSession {
                lastError = "Last.fm session expired — scrobble kept for retry"
                cache.append(item); persist()
            } catch LastFMClient.LastFMError.retryable {
                cache.append(item); persist()
            } catch is URLError {
                cache.append(item); persist()
            } catch {
                // Permanently rejected: drop, do not retry.
            }
            await flushCache()
        }
    }

    private func loadCache() {
        guard let stored = file.value else { return }
        cache = stored
        pendingCount = cache.count
    }

    private func persist() {
        pendingCount = cache.count
        file.save(cache)
    }
}
