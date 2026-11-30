import Foundation

struct ApplePageCard: Sendable, Hashable, Codable {
    var title: String
    var subtitle: String?
    var artworkURL: URL?
    var url: URL?
    var isExplicit: Bool = false
    var storeID: String? = nil
}

struct ApplePageShelf: Sendable, Hashable, Codable {
    var heading: String
    var cards: [ApplePageCard]
}

struct AppleArtistPage: Sendable, Codable {
    var bannerURL: URL? = nil
    var shelves: [ApplePageShelf] = []
    var topSongOrder: [String] = []
    var bio: String? = nil
    var genres: [String] = []
    var bornDate: String? = nil
    var origin: String? = nil
    var headerVideoURL: URL? = nil
    var headerVideoPoster: URL? = nil
    var backdropURL: URL? = nil
    var artistLogoTemplate: URL? = nil
    var artistLogoHeight: Int? = nil

    var hasContent: Bool {
        bannerURL != nil || !shelves.isEmpty || bio != nil || bornDate != nil || origin != nil
    }

    func cards(for heading: String) -> [ApplePageCard] {
        shelves.first { $0.heading.lowercased() == heading.lowercased() }?.cards ?? []
    }

    var bornFacts: (born: String?, from: String?) {
        if bornDate != nil || origin != nil { return (bornDate, origin) }
        guard let bio else { return (nil, nil) }
        let bornLine = #/^Born\s+[^.;]+?\s+in\s+(\p{Lu}[^,;.]*?(?:,\s+\p{Lu}[^,;.]*?)*)\s+in\s+(\d{4})/#
        guard let match = bio.firstMatch(of: bornLine) else { return (nil, nil) }
        return (String(match.2), String(match.1))
    }
}

extension AppleArtistPage {
    static func kept(old: AppleArtistPage?, new: AppleArtistPage, scraped: Bool) -> AppleArtistPage? {
        guard scraped else { return old ?? (new.hasContent ? new : nil) }
        var page = new
        page.bio = new.bio ?? old?.bio
        page.bornDate = new.bornDate ?? old?.bornDate
        page.origin = new.origin ?? old?.origin
        return page
    }

    static func isTotalFailure(landedParts: Int, page: AppleArtistPage?) -> Bool {
        landedParts == 0 && page == nil
    }
}
