import Foundation

protocol PlayedStats: Identifiable where ID == String {
    var playCount: Int { get }
    var seconds: TimeInterval { get }
}

extension PlayedStats {
    var minutes: Int { Int((seconds / 60).rounded()) }
}

enum StatsWindow: String, CaseIterable, Identifiable, Sendable {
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

enum StatsSortMetric: String, CaseIterable, Identifiable, Sendable {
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

struct StatsRanked: Sendable, Equatable {
    let name: String
    let plays: Int
    let artworkURL: URL?
}

struct StatsDay: Identifiable, Sendable, Equatable {
    let id: Int
    let start: Date
    let end: Date
    let seconds: Double
    let artists: [StatsRanked]
    let albums: [StatsRanked]
    let songs: [StatsRanked]

    var range: DateInterval {
        DateInterval(start: start, end: Calendar.current.date(byAdding: .day, value: 1, to: end) ?? end)
    }
}

struct PlayStats: Sendable {
    let summary: StatsSummary
    let days: [StatsDay]

    static let empty = PlayStats(summary: .empty, days: [])
}
