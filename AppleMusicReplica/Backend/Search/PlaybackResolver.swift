import Foundation
import os

/// Turns an *index* hit into something that plays a whole song.
///
/// The split matters: Apple's and Deezer's public APIs are excellent for
/// **identifying** a recording (canonical title, album, artwork, year) but only
/// license a 30-second preview. A preview is a demo, not playback. So a
/// catalog row is resolved here, on demand, against a source that actually
/// serves whole audio for free — in practice YouTube, reached through a source
/// module.
///
/// Resolution is lazy (on tap, not on search) for two reasons: matching costs
/// a YouTube search per track, and burning one for every result row would be
/// both slow and rude to the upstream API.
///
/// The returned `MediaItem` keeps the **catalog** metadata — correct album,
/// artwork and year — and only swaps the source, so the UI stays clean while
/// the audio comes from the full-length provider.
@MainActor
final class PlaybackResolver {
    static let shared = PlaybackResolver()

    /// Resolved full-length items per catalog id. Entries are small metadata
    /// rows, but `clearCache()` has no callers and every resolved track in a
    /// session would otherwise stay for the life of the process, so the map
    /// is BOUNDED: 400 entries, FIFO eviction via an insertion-order array —
    /// the same bound and shape `AppleStoreLookup` uses. 400 covers any
    /// realistic queue-hopping session; an evicted track merely re-resolves
    /// on its next play (one module search), which is what a fresh launch
    /// pays anyway.
    private var cache = LRUCache<String, MediaItem>(limit: 400)

    /// Insert/refresh a resolution, evicting the least-recently-used entry
    /// past the bound.
    private func cacheResolved(_ resolved: MediaItem, for id: String) {
        cache.set(resolved, for: id)
        saved[id] = resolved
        if saved.count > 400 { saved.removeValue(forKey: saved.keys.first!) }
        persistSoon()
    }

    // Matches survive relaunch (a match is a YouTube id: stable, unlike stream
    // links). Replaying a search song skipped ~0.5-0.9s of module search (measured).
    nonisolated private static let savedURL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("resolved-matches.json")
    private lazy var saved: [String: MediaItem] = {
        (try? Data(contentsOf: Self.savedURL))
            .flatMap { try? JSONDecoder().decode([String: MediaItem].self, from: $0) } ?? [:]
    }()
    private var persistTask: Task<Void, Never>?
    private func persistSoon() {
        persistTask?.cancel()
        let snapshot = saved
        persistTask = Task.detached(priority: .utility) {
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            guard !Task.isCancelled, let data = try? JSONEncoder().encode(snapshot) else { return }
            try? data.write(to: Self.savedURL, options: .atomic)
        }
    }
    private let engine = ModuleEngine.shared
    private let registry = ModuleRegistry.shared

    private init() {}

    enum ResolveError: LocalizedError {
        case noSource
        case noMatch

        var errorDescription: String? {
            switch self {
            case .noSource:
                return "No full-length source is installed."
            case .noMatch:
                return "No full-length match for this track."
            }
        }
    }

    /// A playable, full-length item for any search row. Local files and module
    /// rows are already playable and pass straight through.
    func resolveFullLength(_ item: MediaItem) async throws -> MediaItem {
        switch item.source {
        case .localFile, .moduleTrack, .createTrack:
            return item
        case .catalogTrack:
            break
        }

        if let cached = cache.value(for: item.id) ?? saved[item.id] { return cached }

        registry.warmUp()
        guard playbackModule() != nil else { throw ResolveError.noSource }

        var failure: Error?
        for candidate in playbackCandidates(for: item) {
            do {
                let resolved = try await resolve(candidate, presentingAs: item)
                cacheResolved(resolved, for: item.id)
                return resolved
            } catch {
                failure = error
                os_log(.info, "[Playback] %{public}@ via %{public}@ failed: %{public}@",
                       item.title, candidate.sourceLabel, error.localizedDescription)
            }
        }
        throw failure ?? ResolveError.noMatch
    }

    /// The sources to try, best audio first. Falls back to just the row itself
    /// when Search no longer holds the group (its cache is small and evicts).
    private func playbackCandidates(for item: MediaItem) -> [MediaItem] {
        let ranked = SearchService.shared.playbackCandidates(for: item)
        return ranked.isEmpty ? [item] : ranked
    }

    /// Turn one of a recording's sources into something playable.
    ///
    /// The *metadata* always comes from `display` — the best-described row —
    /// so switching which source supplies the audio never changes what the row
    /// or the player reads as.
    private func resolve(_ candidate: MediaItem, presentingAs display: MediaItem) async throws -> MediaItem {
        switch candidate.source {
        case .localFile, .moduleTrack, .createTrack:
            // Already playable: a bundled-module row needs no lookup.
            return candidate.id == display.id ? candidate : Self.rebadge(candidate, as: display)
        case .catalogTrack:
            // Apple and Deezer rows hold only a 30-second preview; find the
            // full-length stream for the *display* row's title and artist.
            return try await resolveViaModule(display)
        }
    }

    /// The same audio source wearing `display`'s title, artist and artwork.
    private static func rebadge(_ candidate: MediaItem, as display: MediaItem) -> MediaItem {
        MediaItem(
            id: display.id,
            title: display.title,
            artistName: display.artistName,
            albumTitle: display.albumTitle,
            albumArtistName: display.albumArtistName,
            duration: (candidate.duration ?? 0) > 0 ? candidate.duration : display.duration,
            artworkURL: display.artworkURL ?? candidate.artworkURL,
            source: candidate.source,
            genre: display.genre,
            year: display.year
        )
    }

    /// Search the playback module for the display row's recording and return it
    /// re-badged as that row.
    private func resolveViaModule(_ item: MediaItem) async throws -> MediaItem {
        guard let module = playbackModule() else { throw ResolveError.noSource }

        // Catalog titles/artists are canonical, so this is a much better query
        // than whatever the user typed.
        let query = "\(item.artistName) \(item.title)"
        let result = try await engine.searchTracks(moduleID: module.moduleID,
                                                   query: query,
                                                   limit: 8)
        guard let match = bestMatch(for: item, in: result.tracks) else {
            throw ResolveError.noMatch
        }

        let resolved = MediaItem(
            id: item.id,
            title: item.title,
            artistName: item.artistName,
            albumTitle: item.albumTitle,
            albumArtistName: item.albumArtistName,
            // YouTube search does not report length, so the catalog's duration
            // (which is accurate) is the one we keep.
            duration: (match.duration ?? 0) > 0 ? match.duration : item.duration,
            artworkURL: item.artworkURL ?? match.artworkURL,
            source: .moduleTrack(moduleID: module.moduleID, trackID: match.id),
            genre: item.genre,
            year: item.year
        )
        cacheResolved(resolved, for: item.id)
        return resolved
    }

    func clearCache() {
        cache.removeAll()
    }

    // MARK: - Module choice

    private func playbackModule() -> ModuleInfo? {
        // Deliberately the registry's single answer, not a local list: Search
        // merges rows using this same module, so they stay in step.
        registry.playbackSource
    }

    // MARK: - Matching

    /// Words that mark a *different* version of the song. A catalog row is
    /// asking for the album recording, so a remix/cover/live take is wrong
    /// unless the catalog title itself says so.
    private static let versionNoise: Set<String> = [
        "remix", "cover", "live", "karaoke", "instrumental", "sped", "nightcore",
        "8d", "lyric", "lyrics", "reaction", "tutorial", "slowed", "reverb",
        "edit", "mix", "mashup", "acoustic", "demo", "teaser", "trailer",
    ]

    /// Tokens that carry no identifying weight.
    private static let stopWords: Set<String> = [
        "the", "a", "an", "and", "of", "feat", "ft", "featuring", "with",
        "official", "video", "audio", "hd", "hq", "mv", "topic", "provided",
        "auto", "generated", "by", "records", "music",
    ]

    func bestMatch(for item: MediaItem, in candidates: [ModuleTrack]) -> ModuleTrack? {
        var best: (track: ModuleTrack, score: Int)?
        for candidate in candidates {
            let score = matchScore(catalog: item, candidate: candidate)
            if score > (best?.score ?? Int.min) {
                best = (candidate, score)
            }
        }
        // Confidence needs BOTH sides: title words count 1, artist words
        // 2, threshold 3 — one title word + one artist word. Title alone
        // ("Hello" matching "Hello" by a different artist) scores 1 and
        // is rejected; we would rather report no match than play the
        // wrong song. YouTube titles that carry the artist count it.
        guard let best, best.score >= 3,
              sharesArtist(catalog: item, candidate: best.track) else { return nil }
        return best.track
    }

    private func sharesArtist(catalog item: MediaItem, candidate: ModuleTrack) -> Bool {
        let queryArtist = tokens(item.artistName)
        guard !queryArtist.isEmpty else { return true }
        return !queryArtist.isDisjoint(with: tokens(candidate.artistName))
            || !queryArtist.isDisjoint(with: tokens(candidate.title))
    }

    func matchScore(catalog item: MediaItem, candidate: ModuleTrack) -> Int {
        let queryTitle = tokens(item.title)
        let queryArtist = tokens(item.artistName)
        let candidateTitle = tokens(candidate.title)
        let candidateArtist = tokens(candidate.artistName)

        var score = 0
        score += queryTitle.intersection(candidateTitle).count
        score += queryArtist.intersection(candidateArtist).count * 2
        // YouTube often carries the artist only in the title.
        score += queryArtist.intersection(candidateTitle).count * 2

        let queried = queryTitle.union(queryArtist)
        for word in candidateTitle where Self.versionNoise.contains(word) && !queried.contains(word) {
            score -= 3
        }

        os_log(.debug, "[Resolve] %{public}@ → %{public}@ scored %d",
               item.title, candidate.title, score)
        return score
    }

    private func tokens(_ text: String) -> Set<String> {
        let lowered = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        var output = Set<String>()
        var current = ""
        for character in lowered {
            if character.isLetter || character.isNumber {
                current.append(character)
            } else if !current.isEmpty {
                if !Self.stopWords.contains(current) { output.insert(current) }
                current = ""
            }
        }
        if !current.isEmpty, !Self.stopWords.contains(current) { output.insert(current) }
        return output
    }
}
