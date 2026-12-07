import Combine
import Foundation

struct PlayHistoryEntry: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    var item: MediaItem
    let playedAt: Date
    var secondsListened: TimeInterval? = nil
    var completed: Bool? = nil

    var heardSeconds: TimeInterval { max(5, secondsListened ?? SongLength.usable(item.duration) ?? 180) }
}

protocol PlayedStats: Identifiable where ID == String {
    var playCount: Int { get }
    var seconds: TimeInterval { get }
}

extension PlayedStats {
    var minutes: Int { Int((seconds / 60).rounded()) }
}

@MainActor
final class PlayHistoryStore: ObservableObject {
    static let shared = PlayHistoryStore()

    @Published private(set) var entries: [PlayHistoryEntry] = []
    @Published private(set) var statsEntries: [PlayHistoryEntry] = []

    private static let maxEntries = 50_000
    private let file: SavedFile<[PlayHistoryEntry]>
    private let settings: FileDefaults

    @Published private(set) var statsRevision = 0

    private convenience init() {
        self.init(file: SavedFile("Play History.json", format: .json), settings: .shared)
    }

    init(file: SavedFile<[PlayHistoryEntry]>, settings: FileDefaults) {
        self.file = file
        self.settings = settings
        let stored = file.value ?? []
        statsEntries = Self.restoredEntries(stored)
        entries = Self.queueEntries(statsEntries, clearedAt: Self.queueClearedAt(settings))
        if statsEntries != stored { file.save(statsEntries) }
    }

    private static let queueClearedKey = "playHistory.queueClearedAt"

    private static func queueClearedAt(_ settings: FileDefaults) -> Date? {
        guard let stamp = settings.object(forKey: queueClearedKey) as? Double else { return nil }
        return Date(timeIntervalSinceReferenceDate: stamp)
    }

    private static func queueEntries(_ all: [PlayHistoryEntry], clearedAt: Date?) -> [PlayHistoryEntry] {
        guard let clearedAt else { return all }
        return all.filter { $0.playedAt > clearedAt }
    }

    nonisolated static func restoredEntries(_ entries: [PlayHistoryEntry]) -> [PlayHistoryEntry] {
        let documents = DatabaseStore.folder.path
        return entries.map { entry in
            var entry = entry
            entry.item = DatabaseStore.rebasedToDocuments(entry.item, documents: documents)
            return entry
        }
    }

    func record(_ item: MediaItem,
                at date: Date = Date(),
                secondsListened: TimeInterval? = nil,
                completed: Bool? = nil) {
        if let first = statsEntries.first,
           first.item.id == item.id,
           abs(date.timeIntervalSince(first.playedAt)) < 3.0 {
            if let secondsListened, (first.secondsListened ?? 0) < secondsListened {
                change {
                    $0[0].secondsListened = secondsListened
                    $0[0].completed = completed ?? first.completed
                }
            }
            return
        }
        change {
            $0.insert(PlayHistoryEntry(id: UUID(), item: item, playedAt: date,
                                       secondsListened: secondsListened, completed: completed),
                      at: 0)
        }
    }

    func clear() {
        let newest = statsEntries.first?.playedAt ?? Date()
        settings.set(max(newest, Date()).timeIntervalSinceReferenceDate, forKey: Self.queueClearedKey)
        entries = []
        statsRevision += 1
    }

    func removeEntries(where isRemoved: (PlayHistoryEntry) -> Bool) {
        guard statsEntries.contains(where: isRemoved) else { return }
        change { $0.removeAll(where: isRemoved) }
    }

    private var albumPlays: (revision: Int, counts: [String: Int])?

    func albumPlayCounts() -> [String: Int] {
        if let albumPlays, albumPlays.revision == statsRevision { return albumPlays.counts }
        var counts: [String: Int] = [:]
        for entry in statsEntries {
            if let key = ArtworkStore.albumKey(for: entry.item) { counts[key, default: 0] += 1 }
        }
        albumPlays = (statsRevision, counts)
        return counts
    }

    private func change(_ body: (inout [PlayHistoryEntry]) -> Void) {
        var next = statsEntries
        body(&next)
        if next.count > Self.maxEntries { next.removeLast(next.count - Self.maxEntries) }
        statsEntries = next
        entries = Self.queueEntries(next, clearedAt: Self.queueClearedAt(settings))
        statsRevision += 1
        file.save(next)
    }

    enum StatsWindow: String, CaseIterable, Identifiable {
        case days7 = "7 Days"
        case months1 = "1 Month"
        case months3 = "3 Months"
        case months6 = "6 Months"
        case months12 = "12 Months"
        case lifetime = "Overall"

        var id: String { rawValue }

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

    struct ArtistStats: PlayedStats, Sendable {
        var id: String { artistName.lowercased() }
        let artistName: String
        let artworkURL: URL?
        let playCount: Int
        let seconds: TimeInterval
    }

    struct SongStats: PlayedStats, Sendable {
        var id: String { track.id }
        let track: MediaItem
        let playCount: Int
        let seconds: TimeInterval
    }

    struct AlbumStats: PlayedStats, Sendable {
        let id: String
        let albumTitle: String
        let artistName: String
        let artworkURL: URL?
        let playCount: Int
        let seconds: TimeInterval
    }

    private struct Bucket {
        let first: MediaItem
        var pictured: MediaItem?
        var count = 0
        var seconds: TimeInterval = 0
        var shown: MediaItem { pictured ?? first }

        init(first: MediaItem) { self.first = first }

        mutating func add(_ item: MediaItem, seconds added: TimeInterval) {
            if pictured == nil, item.artworkURL != nil { pictured = item }
            count += 1
            seconds += added
        }
    }

    struct StatsSummary: Sendable {
        let totalMinutes: Int
        let totalSeconds: TimeInterval
        let totalStreams: Int
        let uniqueSongs: Int
        let uniqueArtists: Int
        let uniqueAlbums: Int
        let streakDays: Int
        let topArtists: [ArtistStats]
        let topSongs: [SongStats]
        let topAlbums: [AlbumStats]

        static let empty = StatsSummary(totalMinutes: 0, totalSeconds: 0, totalStreams: 0,
                                        uniqueSongs: 0, uniqueArtists: 0, uniqueAlbums: 0,
                                        streakDays: 0, topArtists: [], topSongs: [], topAlbums: [])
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
        let cal = Calendar.current

        var artists: [String: Bucket] = [:]
        var songs: [String: Bucket] = [:]
        var albums: [String: Bucket] = [:]
        let activeDays = Set(entries.map { cal.dateComponents([.year, .month, .day], from: $0.playedAt) })

        for entry in filtered {
            let secs = entry.heardSeconds
            totalSeconds += secs

            let songKey = "\(entry.item.title.lowercased())|\(entry.item.artistName.lowercased())"
            songs[songKey, default: Bucket(first: entry.item)].add(entry.item, seconds: secs)

            let rawArtist = entry.item.libraryArtist
            if !rawArtist.isEmpty {
                artists[rawArtist.lowercased(), default: Bucket(first: entry.item)].add(entry.item, seconds: secs)
            }

            if let albumKey = ArtworkStore.albumKey(for: entry.item) {
                albums[albumKey, default: Bucket(first: entry.item)].add(entry.item, seconds: secs)
            }
        }

        let rankMinutesFirst = (metric == .minutes)
        func ranked<S: PlayedStats>(_ stats: [S]) -> [S] {
            stats.sorted {
                if $0.seconds == $1.seconds, $0.playCount == $1.playCount { return $0.id < $1.id }
                return Self.rankByMetric(rankMinutesFirst: rankMinutesFirst,
                                         aSecs: $0.seconds, aCount: $0.playCount,
                                         bSecs: $1.seconds, bCount: $1.playCount)
            }
        }
        let topArtists = ranked(artists.values.map {
            ArtistStats(artistName: $0.first.libraryArtist, artworkURL: $0.pictured?.artworkURL,
                        playCount: $0.count, seconds: $0.seconds)
        })
        let topSongs = ranked(songs.values.map {
            SongStats(track: $0.shown, playCount: $0.count, seconds: $0.seconds)
        })
        let topAlbums = ranked(albums.map { key, bucket in
            AlbumStats(id: key, albumTitle: MediaItem.nonBlank(bucket.first.albumTitle) ?? "",
                       artistName: bucket.first.libraryArtist, artworkURL: bucket.pictured?.artworkURL,
                       playCount: bucket.count, seconds: bucket.seconds)
        })

        return StatsSummary(
            totalMinutes: Int((totalSeconds / 60.0).rounded()),
            totalSeconds: totalSeconds,
            totalStreams: filtered.count,
            uniqueSongs: songs.count,
            uniqueArtists: artists.count,
            uniqueAlbums: albums.count,
            streakDays: computeCurrentStreak(activeDays: activeDays, calendar: cal, now: now),
            topArtists: topArtists,
            topSongs: topSongs,
            topAlbums: topAlbums
        )
    }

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
        let today = calendar.dateComponents([.year, .month, .day], from: now)
        let firstOffset = activeDays.contains(today) ? 0 : 1
        var streak = 0
        for offset in firstOffset...(firstOffset + activeDays.count) {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: now),
                  activeDays.contains(calendar.dateComponents([.year, .month, .day], from: date)) else { break }
            streak += 1
        }
        return streak
    }
}
