import Foundation

enum ArtistSongSource: Equatable, Hashable, Sendable {
    case tracker
    case library
    case apple
}

enum ArtistMenuPlace: Equatable, Sendable {
    case trackers
    case library
    case search

    var sources: [ArtistSongSource] {
        switch self {
        case .trackers: [.tracker]
        case .library, .search: [.library, .apple]
        }
    }

    func songs<Song: Sendable>(isolation: isolated (any Actor)? = #isolation,
                     from load: (ArtistSongSource) async -> [Song]) async -> [Song] {
        for source in sources {
            let found = await load(source)
            if !found.isEmpty { return found }
        }
        return []
    }
}
