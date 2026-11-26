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

    private let matches = Store<String, MediaItem>(StorePolicy(
        name: "ResolvedMatches",
        version: PlaybackResolver.matchRulesVersion,
        memoryLimit: 400,
        isFresh: { _, _ in true },
        discardAfter: 365 * 24 * 60 * 60
    ))
    private let registry = ModuleRegistry.shared
    private nonisolated static let matchRulesVersion = 4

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

    func resolveFullLength(_ item: MediaItem) async throws -> MediaItem {
        switch item.source {
        case .localFile, .moduleTrack, .createTrack:
            return item
        case .catalogTrack:
            break
        }

        let start = CFAbsoluteTimeGetCurrent()
        registry.warmUp()
        guard let module = registry.playbackSource else { throw ResolveError.noSource }
        let key = "\(module.moduleID) \(item.id)"
        if case .fresh(let hit) = matches.cached(key) {
            logSource(item, "memory", start)
            return hit
        }
        var source = matches.isLoading(key) ? "network" : "disk"
        let resolved = try await matches.value(key) { _ in
            source = "network"
            return try await self.resolveLive(item, via: module)
        }
        logSource(item, source, start)
        return resolved
    }

    private func logSource(_ item: MediaItem, _ source: String, _ start: CFAbsoluteTime) {
        TouchLog.log("stream match \(item.id) from \(source) \(Int((CFAbsoluteTimeGetCurrent() - start) * 1000))ms")
    }

    private func resolveLive(_ item: MediaItem, via module: ModuleInfo) async throws -> MediaItem {
        var failure: Error?
        var searched = false
        for candidate in SearchService.shared.playbackCandidates(for: item) {
            if case .catalogTrack = candidate.source {
                guard !searched else { continue }
                searched = true
            }
            do {
                return try await resolve(candidate, presentingAs: item, via: module)
            } catch {
                failure = error
                os_log(.info, "[Playback] %{public}@ via %{public}@ failed: %{public}@",
                       item.title, candidate.sourceLabel, error.localizedDescription)
            }
        }
        throw failure ?? ResolveError.noMatch
    }

    private func resolve(_ candidate: MediaItem, presentingAs display: MediaItem,
                         via module: ModuleInfo) async throws -> MediaItem {
        switch candidate.source {
        case .localFile, .moduleTrack, .createTrack:
            return Self.rebadge(candidate, as: display)
        case .catalogTrack:
            // Apple and Deezer rows hold only a 30-second preview; find the
            // full-length stream for the *display* row's title and artist.
            return try await resolveViaModule(display, module: module)
        }
    }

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

    private func resolveViaModule(_ item: MediaItem, module: ModuleInfo) async throws -> MediaItem {
        let query = "\(item.artistName) \(item.title)"
        let tracks = try await registry.tracks(query: query, module: module, limit: 8)
        guard let match = bestMatch(for: item, in: tracks) else {
            throw ResolveError.noMatch
        }

        let resolved = MediaItem(
            id: item.id,
            title: item.title,
            artistName: item.artistName,
            albumTitle: item.albumTitle,
            albumArtistName: item.albumArtistName,
            duration: (match.duration ?? 0) > 0 ? match.duration : item.duration,
            artworkURL: item.artworkURL ?? match.artworkURL,
            source: .moduleTrack(moduleID: module.moduleID, trackID: match.id),
            genre: item.genre,
            year: item.year
        )
        return resolved
    }

    private static let versionNoise = CatalogMerge.otherVersionWords.union([
        "lyric", "lyrics", "reaction", "tutorial", "edit", "mix", "teaser", "trailer",
    ])

    private static let stopWords: Set<String> = [
        "the", "a", "an", "and", "of", "feat", "ft", "featuring", "with",
        "official", "video", "audio", "hd", "hq", "mv", "topic", "provided",
        "auto", "generated", "by", "records", "music",
    ]

    func bestMatch(for item: MediaItem, in candidates: [ModuleTrack]) -> ModuleTrack? {
        var best: (track: ModuleTrack, score: Int)?
        let queryTitle = wanted(item.title)
        for candidate in candidates
        where (queryTitle.isEmpty || !queryTitle.isDisjoint(with: words(candidate.title)))
            && sharesArtist(catalog: item, candidate: candidate) {
            let score = matchScore(catalog: item, candidate: candidate)
            if score > (best?.score ?? Int.min) {
                best = (candidate, score)
            }
        }
        guard let best, best.score >= 3 else { return nil }
        return best.track
    }

    private func sharesArtist(catalog item: MediaItem, candidate: ModuleTrack) -> Bool {
        let leadArtist = wanted(item.primaryArtistName)
        guard !leadArtist.isEmpty else { return true }
        return leadArtist.isSubset(of: words(candidate.artistName).union(words(candidate.title)))
    }

    private func matchScore(catalog item: MediaItem, candidate: ModuleTrack) -> Int {
        let queryTitle = wanted(item.title)
        let queryArtist = wanted(item.artistName)
        let candidateTitle = words(candidate.title)
        let candidateArtist = words(candidate.artistName)

        var score = 0
        score += queryTitle.intersection(candidateTitle).count
        score += queryArtist.intersection(candidateArtist.union(candidateTitle)).count * 2

        let queried = queryTitle.union(queryArtist)
        for word in candidateTitle where Self.versionNoise.contains(word) && !queried.contains(word) {
            score -= 3
        }
        return score
    }

    private func words(_ text: String) -> Set<String> {
        let lowered = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        return Set(lowered.split { !$0.isLetter && !$0.isNumber }.map(String.init))
    }

    private func wanted(_ text: String) -> Set<String> {
        let all = words(text)
        let kept = all.subtracting(Self.stopWords)
        return kept.isEmpty ? all : kept
    }
}
