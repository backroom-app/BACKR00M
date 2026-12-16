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
    private let moduleLanes: ModuleScrobbles?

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
        moduleLanes = cacheURL == nil ? ModuleScrobbles() : nil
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
        guard isConfigured || moduleLanes != nil,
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
            threshold: PlaybackRules.listenThreshold(duration: duration)
        )
        // "As soon as a user starts listening to a track" — never retried.
        moduleLanes?.nowPlaying(item)
        guard isConfigured else { return }
        Task {
            do { try await nowPlayingLastFM(item) }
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

    func playbackEnded() {
        active = nil
    }


    /// Send cached scrobbles (oldest first) before new ones, ≤ 50 per request.
    func flushCache() async {
        await moduleLanes?.flushAll()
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
        lastError = nil
        while !cache.isEmpty {
            let batch = Array(cache.prefix(50))
            do {
                let receipt = try await sendLastFM(batch)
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
    }


    private func submitScrobble() {
        guard var play = active else { return }
        play.submitted = true
        active = play
        let item = play.item
        moduleLanes?.submit(item)
        guard isConfigured else { return }
        Task {
            do {
                _ = try await sendLastFM([item])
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

    private func lastFMCredentials() -> [ModuleHandoff.Credential] {
        guard let key = LastFMClient.storedAPIKey(), let secret = LastFMClient.storedAPISecret(),
              let session = LastFMClient.storedSession(), let host = LastFMClient.endpoint.host else { return [] }
        return [ModuleHandoff.Credential(name: "lastfmKey", value: key, hosts: [host], signs: true),
                ModuleHandoff.Credential(name: "lastfmSecret", value: secret, hosts: [host], signs: true),
                ModuleHandoff.Credential(name: "lastfmSession", value: session.key, hosts: [host], signs: true)]
    }

    private func sendLastFM(_ items: [ScrobbleItem]) async throws -> LastFMClient.ScrobbleReceipt {
        let handing = lastFMCredentials()
        if moduleLanes != nil, !handing.isEmpty,
           let answer = await ModuleRegistry.shared.scrobble(target: "lastfm", items, handing: handing) {
            switch answer {
            case .sent(let accepted, let ignored): return LastFMClient.ScrobbleReceipt(accepted: accepted, ignored: ignored)
            case .signedOut: throw LastFMClient.LastFMError.invalidSession
            case .retry: throw LastFMClient.LastFMError.retryable(code: 0, message: "Last.fm is busy")
            case .rejected: throw LastFMClient.LastFMError.rejected(code: 0, message: "Last.fm refused the scrobble")
            }
        }
        return try await client.scrobble(items)
    }

    private func nowPlayingLastFM(_ item: ScrobbleItem) async throws {
        let handing = lastFMCredentials()
        if moduleLanes != nil, !handing.isEmpty, await ModuleRegistry.shared.nowPlaying(target: "lastfm", item, handing: handing) { return }
        try await client.updateNowPlaying(item)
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
