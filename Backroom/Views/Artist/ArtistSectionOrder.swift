import Foundation

enum ArtistShelf: String, CaseIterable, Codable, Sendable {
    case topSongs, essentials, albums, groups, videos, playlists, singles, appearsOn, moreToHear, about, similar

    var title: String {
        switch self {
        case .topSongs: "Top Songs"
        case .essentials: "Essential Albums"
        case .albums: "Albums"
        case .groups: "Your Groups"
        case .videos: "Music Videos"
        case .playlists: "Artist Playlists"
        case .singles: "Singles & EPs"
        case .appearsOn: "Appears On"
        case .moreToHear: "More To Hear"
        case .about: "About"
        case .similar: "Similar Artists"
        }
    }
}

enum ArtistShelfPage: Equatable, Sendable {
    case albums, groups, singles, compilations, featured
}

enum ArtistSectionOrder {
    static let key = "artist.sectionOrder.v1"

    static func arranged(saved: [String]) -> [ArtistShelf] {
        var order: [ArtistShelf] = []
        for name in saved {
            if let shelf = ArtistShelf(rawValue: name), !order.contains(shelf) { order.append(shelf) }
        }
        let standard = ArtistShelf.allCases
        for (index, shelf) in standard.enumerated() where !order.contains(shelf) {
            let before = standard[..<index].last { order.contains($0) }
            let at = before.flatMap { order.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
            order.insert(shelf, at: at)
        }
        return order
    }

    static func saved(_ order: [ArtistShelf]) -> [String] {
        order.map(\.rawValue)
    }

    static func moving(_ order: [ArtistShelf], from source: IndexSet, to destination: Int) -> [ArtistShelf] {
        let moved = source.sorted().filter { order.indices.contains($0) }.map { order[$0] }
        var rest = order.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        let before = source.filter { $0 < destination }.count
        rest.insert(contentsOf: moved, at: min(max(destination - before, 0), rest.count))
        return rest
    }

    static func libraryPages(_ order: [ArtistShelf]) -> [ArtistShelfPage] {
        order.flatMap { shelf -> [ArtistShelfPage] in
            switch shelf {
            case .albums: [.albums]
            case .groups: [.groups]
            case .singles: [.singles]
            case .appearsOn: [.compilations, .featured]
            default: []
            }
        }
    }

    static func libraryPage(for shelf: ArtistShelf) -> ArtistShelfPage? {
        switch shelf {
        case .albums: .albums
        case .groups: .groups
        case .singles: .singles
        case .appearsOn: .featured
        default: nil
        }
    }
}
