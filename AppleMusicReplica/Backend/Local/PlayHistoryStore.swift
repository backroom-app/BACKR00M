import Combine
import Foundation

/// One listened track: a full `MediaItem` snapshot (so rows render artwork
/// even for module tracks) plus when it played.
struct PlayHistoryEntry: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    let item: MediaItem
    let playedAt: Date
    /// Seconds actually listened before skip/completion (nil on legacy entries -> defaults to item.duration ?? 180).
    var secondsListened: TimeInterval? = nil
    /// True when the track reached scrobble threshold or natural end.
    var completed: Bool? = nil
}

/// Recently listened tracks + full lifetime listening history for the stats.fm
/// tab and the queue overlay's History list. Persisted to `Play History.json`
/// next to the database, newest first, capped at 50,000 entries (~4 MB).
/// Consecutive repeats within 3 seconds collapse into one entry.
@MainActor
final class PlayHistoryStore: ObservableObject {
    static let shared = PlayHistoryStore()

    @Published private(set) var entries: [PlayHistoryEntry] = []

    private static let maxEntries = 50_000
    private static var fileURL: URL {
        DatabaseStore.folder.appendingPathComponent("Play History.json")
    }

    @Published private(set) var statsRevision = 0

    private init() {
        let stored = Self.load()
        entries = Self.restoredEntries(stored)
        if entries != stored { persistSoon() }
    }

    nonisolated static func restoredEntries(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry] {
        entries.map { entry in
            PlayHistoryEntry(id: entry.id,
                             item: DatabaseStore.rebasedToDocuments(entry.item, documents: DatabaseStore.folder.path),
                             playedAt: entry.playedAt,
                             secondsListened: entry.secondsListened,
                             completed: entry.completed)
        }
    }

    func record(_ item: MediaItem,
                at date: Date = Date(),
                secondsListened: TimeInterval? = nil,
                completed: Bool? = nil) {
        // Guard against the natural-end -> startEngine double-fire within 3 seconds
        // for the exact same track, while still recording intentional replays.
        if let first = entries.first,
           first.item.id == item.id,
           abs(date.timeIntervalSince(first.playedAt)) < 3.0 {
            if let secondsListened, (first.secondsListened ?? 0) < secondsListened {
                entries[0].secondsListened = secondsListened
                entries[0].completed = completed ?? first.completed
                statsRevision += 1
                persistSoon()
            }
            return
        }
        entries.insert(
            PlayHistoryEntry(id: UUID(),
                             item: item,
                             playedAt: date,
                             secondsListened: secondsListened,
                             completed: completed),
            at: 0
        )
        if entries.count > Self.maxEntries {
            entries.removeLast(entries.count - Self.maxEntries)
        }
        statsRevision += 1
        persistSoon()
    }

    /// Bulk-import external streaming history entries (e.g. Spotify / Last.fm JSON),
    /// deduplicating by `(item.id, round(playedAt))` and sorting newest-first.
    func importEntries(_ imported: [PlayHistoryEntry]) {
        guard !imported.isEmpty else { return }
        var seen = Set(entries.map { "\($0.item.id)#\(Int($0.playedAt.timeIntervalSince1970))" })
        for entry in imported {
            let key = "\(entry.item.id)#\(Int(entry.playedAt.timeIntervalSince1970))"
            if seen.insert(key).inserted {
                entries.append(entry)
            }
        }
        entries.sort { $0.playedAt > $1.playedAt }
        if entries.count > Self.maxEntries {
            entries.removeLast(entries.count - Self.maxEntries)
        }
        statsRevision += 1
        persistSoon()
    }

    func clear() {
        entries = []
        statsRevision += 1
        persistSoon()
    }

    /// Drops the entries `isRemoved` matches (a signed-out account's uploads).
    func removeEntries(where isRemoved: (PlayHistoryEntry) -> Bool) {
        let count = entries.count
        entries.removeAll(where: isRemoved)
        guard entries.count != count else { return }
        statsRevision += 1
        persistSoon()
    }

    private static func load() -> [PlayHistoryEntry] {
        guard let data = try? Data(contentsOf: fileURL),
              let entries = try? JSONDecoder().decode([PlayHistoryEntry].self, from: data) else {
            return []
        }
        return entries
    }

    /// Coalesced persistence: skips/plays arrive in bursts, and each one
    /// used to synchronously encode + atomically rewrite the whole file
    /// (up to ~4 MB at the 50k cap) on the main actor — a hitch per track.
    /// Writes now debounce 1.5 s and run off-main; the in-memory entries
    /// are the source of truth meanwhile. Explicit `clear()` goes through
    /// the same path (the store, not the file, is what the UI reads).
    private var persistTask: Task<Void, Never>?
    private func persistSoon() {
        persistTask?.cancel()
        persistTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled, let self else { return }
            let snapshot = self.entries
            let fileURL = Self.fileURL
            await Task.detached(priority: .utility) {
                if let data = try? JSONEncoder().encode(snapshot) {
                    try? AppDataRegistry.write(data, to: fileURL)
                }
            }.value
        }
    }

    // MARK: - stats.fm Analytics Engine

    enum StatsWindow: String, CaseIterable, Identifiable {
        case days7 = "7 Days"
        case months1 = "1 Month"
        case months3 = "3 Months"
        case months6 = "6 Months"
        case months12 = "12 Months"
        case lifetime = "Overall"

        var id: String { rawValue }

        /// Compact label for the period pill (7D…All).
        var shortLabel: String {
            switch self {
            case .days7: return "7D"
            case .months1: return "1M"
            case .months3: return "3M"
            case .months6: return "6M"
            case .months12: return "12M"
            case .lifetime: return "All"
            }
        }

        var cutoffDate: Date? { cutoff(from: Date()) }

        func cutoff(from now: Date) -> Date? {
            switch self {
            case .days7: return now.addingTimeInterval(-7 * 86_400)
            case .months1: return now.addingTimeInterval(-30 * 86_400)
            case .months3: return now.addingTimeInterval(-90 * 86_400)
            case .months6: return now.addingTimeInterval(-180 * 86_400)
            case .months12: return now.addingTimeInterval(-365 * 86_400)
            case .lifetime: return nil
            }
        }
    }

    enum StatsSortMetric: String, CaseIterable, Identifiable {
        case minutes = "Minutes"
        case streams = "Streams"

        var id: String { rawValue }
    }

    struct ArtistStats: Identifiable, Sendable {
        var id: String { artistName.lowercased() }
        let artistName: String
        let artworkURL: URL?
        let playCount: Int
        let seconds: TimeInterval
        var minutes: Int { Int((seconds / 60.0).rounded()) }
    }

    struct SongStats: Identifiable, Sendable {
        var id: String { track.id }
        let track: MediaItem
        let playCount: Int
        let seconds: TimeInterval
        var minutes: Int { Int((seconds / 60.0).rounded()) }
    }

    struct AlbumStats: Identifiable, Sendable {
        var id: String { albumTitle.lowercased() }
        let albumTitle: String
        let artistName: String
        let artworkURL: URL?
        let playCount: Int
        let seconds: TimeInterval
        var minutes: Int { Int((seconds / 60.0).rounded()) }
    }

    struct RecentStreamEvent: Identifiable, Sendable {
        let id: UUID
        let track: MediaItem
        let playedAt: Date
        let seconds: TimeInterval
    }

    struct StatsSummary: Sendable {
        let totalMinutes: Int
        let totalSeconds: TimeInterval
        let totalStreams: Int
        let uniqueSongs: Int
        let uniqueArtists: Int
        let uniqueAlbums: Int
        let streakDays: Int
        let hourlySeconds: [Double] // 24 buckets (0...23)
        let topArtists: [ArtistStats]
        let topSongs: [SongStats]
        let topAlbums: [AlbumStats]
        let recentEvents: [RecentStreamEvent]

        static let empty = StatsSummary(totalMinutes: 0, totalSeconds: 0, totalStreams: 0,
                                        uniqueSongs: 0, uniqueArtists: 0, uniqueAlbums: 0,
                                        streakDays: 0, hourlySeconds: [Double](repeating: 0, count: 24),
                                        topArtists: [], topSongs: [], topAlbums: [], recentEvents: [])
    }

    nonisolated static func tally(entries: [PlayHistoryEntry],
                                  window: StatsWindow,
                                  sortBy metric: StatsSortMetric,
                                  now: Date = Date()) -> StatsSummary {
        let cutoff = window.cutoff(from: now)
        let filtered = entries.filter { entry in
            guard let cutoff else { return true }
            return entry.playedAt >= cutoff
        }

        var totalSeconds: TimeInterval = 0
        var hourly = [Double](repeating: 0, count: 24)
        let cal = Calendar.current

        var artistBuckets: [String: (name: String, art: URL?, count: Int, secs: TimeInterval)] = [:]
        var songBuckets: [String: (track: MediaItem, count: Int, secs: TimeInterval)] = [:]
        var albumBuckets: [String: (title: String, artist: String, art: URL?, count: Int, secs: TimeInterval)] = [:]
        var activeDays = Set<DateComponents>()

        for entry in filtered {
            let secs = max(5, entry.secondsListened ?? entry.item.duration ?? 180)
            totalSeconds += secs
            let hour = cal.component(.hour, from: entry.playedAt)
            if (0..<24).contains(hour) {
                hourly[hour] += secs
            }
            let dayComp = cal.dateComponents([.year, .month, .day], from: entry.playedAt)
            activeDays.insert(dayComp)

            // Song bucket
            let songKey = "\(entry.item.title.lowercased())|\(entry.item.artistName.lowercased())"
            if var sb = songBuckets[songKey] {
                sb.count += 1
                sb.secs += secs
                if sb.track.artworkURL == nil, entry.item.artworkURL != nil {
                    sb.track = entry.item
                }
                songBuckets[songKey] = sb
            } else {
                songBuckets[songKey] = (entry.item, 1, secs)
            }

            // Artist bucket
            let rawArtist = entry.item.libraryArtist // same primary-artist rule as Library > Artists
            if !rawArtist.isEmpty {
                let aKey = rawArtist.lowercased()
                if var ab = artistBuckets[aKey] {
                    ab.count += 1
                    ab.secs += secs
                    if ab.art == nil, let art = entry.item.artworkURL { ab.art = art }
                    artistBuckets[aKey] = ab
                } else {
                    artistBuckets[aKey] = (rawArtist, entry.item.artworkURL, 1, secs)
                }
            }

            // Album bucket
            if let rawAlbum = entry.item.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
               !rawAlbum.isEmpty {
                let alKey = rawAlbum.lowercased()
                if var alb = albumBuckets[alKey] {
                    alb.count += 1
                    alb.secs += secs
                    if alb.art == nil, let art = entry.item.artworkURL { alb.art = art }
                    albumBuckets[alKey] = alb
                } else {
                    albumBuckets[alKey] = (rawAlbum, rawArtist, entry.item.artworkURL, 1, secs)
                }
            }
        }

        let rankMinutesFirst = (metric == .minutes)
        let topArtists = artistBuckets.values.map {
            ArtistStats(artistName: $0.name, artworkURL: $0.art, playCount: $0.count, seconds: $0.secs)
        }.sorted(by: { (a: ArtistStats, b: ArtistStats) in
            Self.rankByMetric(rankMinutesFirst: rankMinutesFirst,
                              aSecs: a.seconds, aCount: a.playCount,
                              bSecs: b.seconds, bCount: b.playCount)
        })

        let topSongs = songBuckets.values.map {
            SongStats(track: $0.track, playCount: $0.count, seconds: $0.secs)
        }.sorted(by: { (a: SongStats, b: SongStats) in
            Self.rankByMetric(rankMinutesFirst: rankMinutesFirst,
                              aSecs: a.seconds, aCount: a.playCount,
                              bSecs: b.seconds, bCount: b.playCount)
        })

        let topAlbums = albumBuckets.values.map {
            AlbumStats(albumTitle: $0.title, artistName: $0.artist, artworkURL: $0.art, playCount: $0.count, seconds: $0.secs)
        }.sorted(by: { (a: AlbumStats, b: AlbumStats) in
            Self.rankByMetric(rankMinutesFirst: rankMinutesFirst,
                              aSecs: a.seconds, aCount: a.playCount,
                              bSecs: b.seconds, bCount: b.playCount)
        })

        let recentEvents = filtered.prefix(30).map {
            RecentStreamEvent(id: $0.id,
                              track: $0.item,
                              playedAt: $0.playedAt,
                              seconds: $0.secondsListened ?? $0.item.duration ?? 180)
        }

        return StatsSummary(
            totalMinutes: Int((totalSeconds / 60.0).rounded()),
            totalSeconds: totalSeconds,
            totalStreams: filtered.count,
            uniqueSongs: songBuckets.count,
            uniqueArtists: artistBuckets.count,
            uniqueAlbums: albumBuckets.count,
            streakDays: computeCurrentStreak(activeDays: activeDays, calendar: cal, now: now),
            hourlySeconds: hourly,
            topArtists: topArtists,
            topSongs: topSongs,
            topAlbums: topAlbums,
            recentEvents: recentEvents
        )
    }

    /// Minutes-first (or streams-first) ordering with the other metric as
    /// tiebreak. A free function so the three `sorted` calls type-check
    /// independently — the nested ternary in the closure timed out the
    /// solver on device builds.
    private nonisolated static func rankByMetric(rankMinutesFirst: Bool,
                                     aSecs: TimeInterval, aCount: Int,
                                     bSecs: TimeInterval, bCount: Int) -> Bool {
        if rankMinutesFirst {
            if aSecs != bSecs { return aSecs > bSecs }
            return aCount > bCount
        }
        if aCount != bCount { return aCount > bCount }
        return aSecs > bSecs
    }

    private nonisolated static func computeCurrentStreak(activeDays: Set<DateComponents>, calendar: Calendar, now: Date) -> Int {
        guard !activeDays.isEmpty else { return 0 }
        let day = now
        var streak = 0
        for offset in 0..<365 {
            guard let checkDate = calendar.date(byAdding: .day, value: -offset, to: day) else { break }
            let comp = calendar.dateComponents([.year, .month, .day], from: checkDate)
            if activeDays.contains(comp) {
                streak += 1
            } else if offset == 0 {
                // Allow streak to survive if user hasn't listened yet today but listened yesterday
                continue
            } else {
                break
            }
        }
        return streak
    }
}
