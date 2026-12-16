import Foundation
import TrackerKit

@MainActor
enum TrackerSongs {
    static let wantedWhenUnchecked = 25
    static let triedWhenUnchecked = 80
    static let resolveConcurrency = 8

    static func item(_ row: ArtistCatalogView.CatalogRow, artist: Artist, url: URL) -> MediaItem {
        MediaItem(
            id: TrackerSongs.rowID(row, artist: artist),
            title: TrackerRules.cleanTrackTitle(row.track.name.title),
            artistName: TrackerRules.trackArtistName(row.track, trackerArtist: artist.name),
            albumTitle: row.eraName,
            albumArtistName: artist.name,
            duration: TrackerRules.seconds(row.track.trackLength),
            artworkURL: row.coverURL,
            source: .catalogTrack(provider: "tracker",
                                  trackID: row.track.stableID,
                                  streamURL: url),
            trackNumber: row.indexInEra + 1,
            year: TrackerRules.trackYear(row.track)).withCappedTags()
    }

    static func rowID(_ row: ArtistCatalogView.CatalogRow, artist: Artist) -> String {
        "tracker.\(artist.sheetId).\(row.track.stableID)"
    }

    static func playable(for artist: Artist) async -> [MediaItem] {
        guard let response = try? await TrackerAPI.shared.fetchTracker(for: artist) else { return [] }
        let rows = await Work.background { CatalogRegroup.rows(from: response) }
        let saved = await TrackerLinks.saved(for: artist.id)
        var resolved = saved.urls
        var failed = saved.failedIDs
        if !rows.contains(where: { resolved[$0.track.stableID] != nil }) {
            let unchecked = rows.filter { !failed.contains($0.track.stableID) }.prefix(triedWhenUnchecked)
            for (id, answer) in await resolve(Array(unchecked)) {
                switch answer {
                case .found(let url): resolved[id] = url
                case .none: failed.insert(id)
                case .failed: break
                }
            }
            await TrackerLinks.keep(resolved: resolved, failed: failed, for: artist.id)
        }
        var seen: Set<String> = []
        let items = rows.compactMap { row -> MediaItem? in
            guard !failed.contains(row.track.stableID),
                  let url = resolved[row.track.stableID],
                  seen.insert(row.track.stableID).inserted else { return nil }
            return item(row, artist: artist, url: url)
        }
        return TrackerTakes.latestTrackerVersions(items)
    }

    private static func resolve(_ rows: [ArtistCatalogView.CatalogRow]) async -> [String: LinkAnswer] {
        var answers: [String: LinkAnswer] = [:]
        var found = 0
        await withTaskGroup(of: (String, LinkAnswer).self) { group in
            var upcoming = rows.makeIterator()
            for _ in 0..<resolveConcurrency {
                guard let row = upcoming.next() else { break }
                group.addTask { (row.track.stableID, await TrackLinkResolver.answer(track: row.track)) }
            }
            for await (id, answer) in group {
                answers[id] = answer
                if answer.url != nil { found += 1 }
                guard found < wantedWhenUnchecked, !Task.isCancelled else { group.cancelAll(); break }
                if let row = upcoming.next() {
                    group.addTask { (row.track.stableID, await TrackLinkResolver.answer(track: row.track)) }
                }
            }
        }
        return answers
    }
}
