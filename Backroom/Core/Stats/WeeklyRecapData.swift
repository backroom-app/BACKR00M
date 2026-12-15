import Foundation

struct WeeklyRecapData: Sendable, Equatable {
    struct Album: Sendable, Equatable {
        let title: String
        let artist: String
        let artworkURL: URL?
        let plays: Int
        let seconds: TimeInterval
    }

    struct Track: Sendable, Equatable {
        let item: MediaItem
        let plays: Int
    }

    struct Artist: Sendable, Equatable {
        let name: String
        let plays: Int
    }

    struct Sign: Sendable, Equatable {
        let emoji: String
        let title: String
        let detail: String
    }

    let album: Album
    let tracks: [Track]
    let artists: [Artist]
    let sign: Sign?

    static func of(_ entries: [PlayHistoryEntry], week: DateInterval, calendar: Calendar = .current) -> WeeklyRecapData? {
        nil
    }
}
