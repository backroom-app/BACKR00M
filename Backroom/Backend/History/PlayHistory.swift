import Combine
import Foundation
import Observation

@MainActor
@Observable
final class PlayHistory {
    static let shared = PlayHistory(store: .shared, sessions: .shared)

    private(set) var playsVersion = 0

    @ObservationIgnored private let store: PlayHistoryStore
    @ObservationIgnored private let history: HistoryStore
    @ObservationIgnored private var watch: AnyCancellable?
    @ObservationIgnored private var albumCounts: (version: Int, counts: [String: Int])?

    init(store: PlayHistoryStore, sessions: HistoryStore) {
        self.store = store
        self.history = sessions
        watch = store.$statsRevision.sink { [weak self] revision in
            MainActor.assumeIsolated { self?.playsVersion = revision }
        }
    }

    var isEmpty: Bool {
        access(keyPath: \.playsVersion)
        return store.plays.isEmpty
    }

    var recentPlays: [PlayHistoryEntry] {
        access(keyPath: \.playsVersion)
        return store.entries
    }

    func clearRecentPlays() {
        store.clear()
    }

    func albumPlays() -> [String: Int] {
        let version = playsVersion
        if let albumCounts, albumCounts.version == version { return albumCounts.counts }
        var counts: [String: Int] = [:]
        for entry in store.statsEntries {
            if let key = Covers.albumKey(for: entry.item) { counts[key, default: 0] += 1 }
        }
        albumCounts = (version, counts)
        return counts
    }

    func playStats(_ window: StatsWindow) async -> PlayStats {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.userInitiated) {
            PlayStats(summary: PlayHistoryStore.tally(entries: entries, window: window, sortBy: .streams),
                      days: StatsDaily.days(entries: entries, window: window))
        }
    }

    func weeklyRecap(_ week: DateInterval) async -> WeeklyRecapData? {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.userInitiated) { WeeklyRecapData.of(entries, week: week) }
    }

    func sessions(_ key: PlaySessions.Key) async -> PlaySessions.Listing<PlayHistoryEntry> {
        let plays = store.plays
        let headers = history.sessions
        return await Work.background(.userInitiated) { PlaySessions.listing(plays, headers: headers, key: key) }
    }

    func mapDays(_ points: [TrailPoint], in window: DateInterval, by colorBy: MapColorBy) async -> [MapDay] {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.userInitiated) {
            MapDays.days(points, plays: entries, in: window, by: colorBy, calendar: .current)
        }
    }

    func speeding(_ points: [TrailPoint], limits: RoadLimits) async -> [SpeedingMark] {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.utility) {
            Speeding.marks(points, limit: { limits.limit(latitude: $0.latitude, longitude: $0.longitude) }, plays: entries)
        }
    }

    func artistNames() async -> [String] {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.utility) { SessionArtists.names(entries) }
    }

    func artists(in session: SessionHeader) async -> [(name: String, seconds: TimeInterval)] {
        await store.loaded()
        let entries = store.statsEntries
        return await Work.background(.utility) { SessionArtists.artists(in: session, entries: entries) }
    }
}
