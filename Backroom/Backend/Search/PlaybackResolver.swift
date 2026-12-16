import Foundation
import os

/// Turns an *index* hit into something that plays a whole song.
///
/// The split matters: the iTunes and Deezer public APIs are excellent for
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
    private static let log = Logger(subsystem: "backroom", category: "Playback")

    private let saved: Store<String, MediaItem>
    private let matches: SavedMatches<MediaItem>
    private let registry = ModuleRegistry.shared

    private init() {
        saved = Store(StorePolicy(
            name: "ResolvedMatches",
            version: RecordingPick.rulesVersion,
            memoryLimit: 400,
            isFresh: { _, _ in true },
            discardAfter: 365 * 24 * 60 * 60
        ))
        matches = SavedMatches(saved, same: { $0.source == $1.source })
    }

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

    func stream(_ item: MediaItem,
                link: @MainActor (MediaItem) async throws -> URL) async throws -> URL {
        guard case .catalogTrack = item.source else {
            do {
                return try await link(item)
            } catch let error where Self.blocked(error) {
                guard case .moduleTrack(let moduleID, _) = item.source else { throw error }
                return try await otherModules(item, blocked: moduleID, link: link)
            }
        }

        let start = CFAbsoluteTimeGetCurrent()
        registry.warmUp()
        guard let module = registry.playbackSource else { throw ResolveError.noSource }
        let key = Self.key(item, module)
        var source = if case .fresh = saved.peek(key) { "memory" }
            else if saved.isLoading(key) { "network" }
            else { "disk" }
        do {
            return try await matches.play(key, search: {
                source = "network"
                return try await self.resolveLive(item, via: module)
            }, use: { match in
                logSource(item, source, start)
                return try await link(match)
            })
        } catch let error where Self.blocked(error) {
            return try await otherModules(item, blocked: module.moduleID, link: link)
        }
    }

    private static func blocked(_ error: any Error) -> Bool {
        SourceBlock.isBotCheck(error.localizedDescription)
    }

    private func otherModules(_ item: MediaItem, blocked: String,
                              link: @MainActor (MediaItem) async throws -> URL) async throws -> URL {
        let modules = registry.searchSources
        var triedOthers = false
        for id in SourceBlock.fallbacks(order: modules.map(\.moduleID), blocked: blocked) {
            guard let module = modules.first(where: { $0.moduleID == id }) else { continue }
            triedOthers = true
            do {
                let url = try await link(try await resolveViaModule(item, module: module))
                TouchLog.log("stream \(item.id) blocked on \(blocked), playing from \(id)")
                return url
            } catch {
                Self.log.info("\(item.title, privacy: .private) via \(id, privacy: .public) after a block failed: \(SafeLog.error(error), privacy: .public)")
            }
        }
        throw SourceBlock.Blocked(triedOthers: triedOthers)
    }

    func streamFailed(_ item: MediaItem) {
        guard case .catalogTrack = item.source, let module = registry.playbackSource else { return }
        matches.doubt(Self.key(item, module))
    }

    private static func key(_ item: MediaItem, _ module: ModuleInfo) -> String {
        "\(module.moduleID) \(item.id)"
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
                Self.log.info("\(item.title, privacy: .private) via \(candidate.sourceLabel, privacy: .public) failed: \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
            }
        }
        throw failure ?? ResolveError.noMatch
    }

    private func resolve(_ candidate: MediaItem, presentingAs display: MediaItem,
                         via module: ModuleInfo) async throws -> MediaItem {
        switch candidate.source {
        case .localFile, .moduleTrack, .createTrack:
            let other = RecordingPick.Song(title: candidate.title, artist: candidate.artistName,
                                           album: candidate.albumTitle, duration: candidate.duration)
            guard !RecordingPick.otherVersion(Self.song(display), other) else { throw ResolveError.noMatch }
            return Self.rebadge(candidate, as: display)
        case .catalogTrack:
            // iTunes and Deezer rows hold only a 30-second preview; find the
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
        guard let found = pick(for: item, in: tracks) else {
            throw ResolveError.noMatch
        }
        let match = tracks[found.index]
        Self.logVersion(item, match, found)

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

    private static func song(_ item: MediaItem) -> RecordingPick.Song {
        RecordingPick.Song(title: item.title, artist: item.artistName,
                           album: item.albumTitle, duration: item.duration)
    }

    private static func logVersion(_ item: MediaItem, _ match: ModuleTrack, _ pick: RecordingPick.Result) {
        let verdict = pick.ownVersion ? "own version"
            : pick.audios == 1 ? "ONLY ONE AUDIO at the source, not proven to be this version"
            : "NO UPLOAD OF THIS VERSION among \(pick.audios), not proven to be this version"
        TouchLog.log("version audio \(item.id) \"\(item.title)\" [\(item.albumTitle ?? "-") \(SongLength.whole(item.duration))s] "
            + "uses \(match.id) [\(match.albumTitle ?? "-") \(SongLength.whole(match.duration))s]: \(verdict)")
    }

    func bestMatch(for item: MediaItem, in candidates: [ModuleTrack]) -> ModuleTrack? {
        pick(for: item, in: candidates).map { candidates[$0.index] }
    }

    private func pick(for item: MediaItem, in candidates: [ModuleTrack]) -> RecordingPick.Result? {
        let songs = candidates.map {
            RecordingPick.Song(title: $0.title, artist: $0.artistName, album: $0.albumTitle, duration: $0.duration)
        }
        return RecordingPick.pick(Self.song(item), from: songs)
    }
}
