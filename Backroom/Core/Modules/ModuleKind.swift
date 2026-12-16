import Foundation

enum ModuleKind: String, CaseIterable, Sendable {
    case streaming, catalog, lyrics, genius, translation, trackers, wikipedia, animatedArtwork, coverArt, importLists, scrobble

    struct Help: Equatable, Sendable {
        let title: String
        let icon: String
        let does: String
        let cannot: String
    }

    var help: Help {
        switch self {
        case .streaming:
            Help(title: "Streaming", icon: "doc",
                 does: "Finds songs and plays or downloads them. The top one is asked first, also by Import Library.",
                 cannot: "Gets only what you search for and the songs it plays. Never your library or history.")
        case .catalog:
            Help(title: "Apple Web", icon: "magnifyingglass",
                 does: "Reads Apple Music's public pages for Search, artist pages and album facts.",
                 cannot: "Never signs in to Apple Music or sees your Apple account.")
        case .lyrics:
            Help(title: "Lyrics", icon: "quote.bubble",
                 does: "Finds lyrics, synced line by line when it can.",
                 cannot: "Gets only the song's title, artist, album and length.")
        case .genius:
            Help(title: "Genius", icon: "text.quote",
                 does: "Shows what lyric lines mean and artist bios, with the Genius access token you give it.",
                 cannot: "Shows nothing without a token. The token is sent only to api.genius.com.")
        case .translation:
            Help(title: "Translation", icon: "bubble.left.and.bubble.right",
                 does: "Translates lyrics and writes them in Latin letters, line by line, synced lyrics too.",
                 cannot: "Gets only the lyric lines and their language. A reply that changes the lines is not shown.")
        case .trackers:
            Help(title: "Trackers", icon: "list.bullet",
                 does: "Reads community trackers: spreadsheets, tracker sites and their artists, and plays their links.",
                 cannot: "Reads only the tracker addresses it lists, and only links you open.")
        case .wikipedia:
            Help(title: "Wikipedia", icon: "doc.text",
                 does: "Adds the From Wikipedia text at the bottom of album pages and artist About.",
                 cannot: "Never replaces Apple's description.")
        case .animatedArtwork:
            Help(title: "Moving Covers", icon: "photo",
                 does: "Moving covers for the lock screen, Now Playing and album pages.",
                 cannot: "Covers stop at 50 MB and one minute.")
        case .coverArt:
            Help(title: "Cover Art", icon: "photo.on.rectangle",
                 does: "Finds sharper and other covers for an album, to pick from in Edit › Artwork.",
                 cannot: "Covers come only from its own servers, within Backroom's size limits.")
        case .importLists:
            Help(title: "Import", icon: "square.and.arrow.down",
                 does: "Reads playlists from other services and their export files for Import Library.",
                 cannot: "Never sees your password or sign-in: Backroom makes every request to the service.")
        case .scrobble:
            Help(title: "Scrobbling", icon: "radio",
                 does: "Sends the songs you play to Last.fm, ListenBrainz or Backroom.",
                 cannot: "Gets only the songs you play, never your library. Keys go only to that service.")
        }
    }

    static let rulesTitle = "Keeping You Safe"
    static let rulesIcon = "checkmark.shield"

    static let rules = [
        "Every module lists the servers it talks to. Backroom blocks every other server.",
        "Before a module is added, Backroom shows who made it and which servers it talks to. Swiping down keeps nothing.",
        "Modules made by Backroom are pinned to the copy Backroom checked. Any other module is marked Unverified.",
        "Backroom asks again when an update adds a server, or when an unverified module's code changes.",
        "Keys you give a module stay sealed on this iPhone. The module gets a stand-in, and Backroom puts the key only into requests to its own server.",
        "Modules never get your library, history, location, messages or Backroom account.",
        "Every module request shows in Network Activity.",
    ]

    static func kinds(capabilities: [String]) -> [ModuleKind] {
        let mine = Set(capabilities.compactMap(ModuleCapability.kind(of:)))
        return allCases.filter(mine.contains)
    }

    private static let typeNeeds: [(type: String, capability: String, needs: String)] = [
        ("MODULE", "search", "a source module must export `searchTracks`."),
        ("TRACKER", "tracker", "a tracker module must export `resolveLinks` or `readTracker`."),
        ("WEB", "web", "a web module must export `applePage` or `ampGet`."),
        ("LYRICS", "lyrics", "a lyrics module must export `getLyrics`."),
        ("ARTWORK", "animatedArtwork", "an artwork module must export `getAnimatedArtwork` or `getAnimatedArtistArtwork`."),
        ("COVERS", "covers", "a covers module must export `getCovers`."),
        ("SCROBBLE", "scrobble", "a scrobble module must export `scrobble`."),
        ("IMPORT", "import", "an import module must export `readPage` or `readFile`."),
    ]

    static var types: [String] { typeNeeds.map(\.type) }

    static func typeProblem(type: String?, capabilities: [String], shown: String) -> String? {
        guard let need = typeNeeds.first(where: { $0.type == type }), !capabilities.contains(need.capability) else { return nil }
        return "\(shown): \(need.needs)"
    }
}

enum ModuleCapability {
    static let methods: [(capability: String, methods: [String])] = [
        ("search", ["searchTracks"]),
        ("album", ["getAlbum"]),
        ("artist", ["getArtist"]),
        ("playlist", ["getPlaylist"]),
        ("animatedArtwork", ["getAnimatedArtwork", "getAnimatedArtistArtwork"]),
        ("lyrics", ["getLyrics"]),
        ("web", ["applePage", "ampGet"]),
        ("tracker", ["resolveLinks", "readTracker"]),
        ("trackerReader", ["readTracker"]),
        ("trackerArtists", ["getArtists"]),
        ("artistBio", ["getArtistBio"]),
        ("description", ["getDescription"]),
        ("meanings", ["getMeanings"]),
        ("translate", ["translateLines"]),
        ("romanize", ["romanizeLines"]),
        ("covers", ["getCovers"]),
        ("import", ["readPage", "readFile"]),
        ("scrobble", ["scrobble"]),
    ]

    static var all: [String] { methods.map(\.capability) }

    static func of(has: (String) -> Bool) -> [String] {
        methods.filter { $0.methods.contains(where: has) }.map(\.capability)
    }

    static func kind(of capability: String) -> ModuleKind? {
        switch capability {
        case "search", "album", "artist", "playlist": .streaming
        case "web": .catalog
        case "lyrics": .lyrics
        case "meanings", "artistBio": .genius
        case "translate", "romanize": .translation
        case "tracker", "trackerReader", "trackerArtists": .trackers
        case "description": .wikipedia
        case "animatedArtwork": .animatedArtwork
        case "covers": .coverArt
        case "import": .importLists
        case "scrobble": .scrobble
        default: nil
        }
    }
}
