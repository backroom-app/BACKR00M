import Foundation

struct ImportedSong: Equatable, Sendable {
    let title: String
    let artist: String
    var album: String?
    var storeID: String?
}

struct ImportedList: Equatable, Sendable {
    var name: String
    var songs: [ImportedSong]
}

enum WebImportSite: Sendable {
    case exportify, tuneMyMusic, youtubeMusic, spotify, soundcloud, tidal, deezer
    var readsSession: Bool { self != .exportify && self != .tuneMyMusic }

    var address: URL {
        switch self {
        case .exportify: URL(string: "https://exportify.app")!
        case .tuneMyMusic: URL(string: "https://www.tunemymusic.com")!
        case .youtubeMusic: URL(string: "https://music.youtube.com")!
        case .spotify: URL(string: "https://open.spotify.com")!
        case .soundcloud: URL(string: "https://soundcloud.com")!
        case .tidal: URL(string: "https://listen.tidal.com")!
        case .deezer: URL(string: "https://www.deezer.com")!
        }
    }

    var title: String {
        switch self {
        case .exportify: "Exportify"
        case .tuneMyMusic: "TuneMyMusic"
        case .youtubeMusic: "YouTube Music"
        case .spotify: "Spotify"
        case .soundcloud: "SoundCloud"
        case .tidal: "Tidal"
        case .deezer: "Deezer"
        }
    }

    var tip: String? {
        self == .tuneMyMusic ? "Free TuneMyMusic exports up to 500 tracks; pick a few playlists per export. Each export you make here is added to the same import, without doubles." : nil
    }

    var note: String {
        switch self {
        case .exportify: "Exportify is a free third-party tool; Backroom only receives the file you export."
        case .tuneMyMusic: "TuneMyMusic is a third-party tool; Backroom only receives the file you export."
        case .deezer: "Sign in on Deezer's own page. Backroom then reads your favorite tracks and playlists once, on this phone only, and forgets the sign-in when this closes."
        case .tidal: "Sign in on Tidal's own page. Backroom then reads your favorite tracks and playlists once, on this phone only, and forgets the sign-in when this closes."
        case .soundcloud: "Sign in on SoundCloud's own page. Backroom then reads your likes and playlists once, on this phone only, and forgets the sign-in when this closes."
        case .spotify: "Sign in on Spotify's own page. Backroom then reads your playlists and liked songs once, on this phone only, and forgets the sign-in when this closes."
        case .youtubeMusic: "Sign in on YouTube Music's own page. Backroom then reads your playlists and liked songs once, on this phone only, and forgets the sign-in when this closes."
        }
    }
}

enum ImportService: String, CaseIterable, Identifiable, Sendable {
    case spotify = "Spotify"
    case appleMusic = "Apple Music"
    case youtubeMusic = "YouTube Music"
    case tidal = "Tidal"
    case deezer = "Deezer"
    case amazonMusic = "Amazon Music"
    case soundcloud = "SoundCloud"

    var id: String { rawValue }

    var appStoreID: String {
        switch self {
        case .spotify: "324684580"
        case .appleMusic: "1108187390"
        case .youtubeMusic: "1017492454"
        case .tidal: "913943275"
        case .deezer: "292738169"
        case .amazonMusic: "510855668"
        case .soundcloud: "336353151"
        }
    }

    init?(appStoreID: String) {
        guard let service = Self.allCases.first(where: { $0.appStoreID == appStoreID }) else { return nil }
        self = service
    }

    var steps: [String] {
        switch self {
        case .spotify:
            [
                "Tap Import from Spotify and sign in on its page. Backroom reads your playlists and Liked Songs by itself and starts the import.",
                "Or tap Use Exportify, sign in on Exportify's page, and tap Export on a playlist (or Export All, which includes Liked Songs). Backroom catches the file and starts the import.",
                "Or copy a playlist's link in Spotify (Share › Copy Link) and tap Paste Playlist Link. This needs your Spotify Client ID and Secret in Settings › Credentials, and works for public playlists.",
                "Or ask Spotify for your data (spotify.com › Account › Privacy › Download your data) and choose YourLibrary.json and the Playlist files with Choose Export File. A CSV from Exportify or TuneMyMusic works too.",
            ]
        case .appleMusic:
            [
                "Tap Import from Music App and allow access. Your playlists and your Apple Music library come over as playlists.",
                "Or choose the Apple Music Library Tracks.json file from privacy.apple.com (Request a copy of your data).",
            ]
        case .youtubeMusic:
            [
                "Tap Import from YouTube Music and sign in on its page. Backroom reads your playlists and Liked Music by itself and starts the import.",
                "Or go to takeout.google.com, pick only YouTube and YouTube Music, and include music library songs.",
                "Open the download in Files, then choose music library songs.csv with Choose Export File.",
            ]
        case .deezer:
            [
                "Tap Import from Deezer and sign in on its page. Backroom reads your favorite tracks and playlists by itself and starts the import.",
                "Or copy your Deezer profile link (Profile › Share › Copy Link) and tap Paste Profile Link. Public playlists and loved tracks come over with no limit.",
                "Or export a CSV from tunemymusic.com or soundiiz.com yourself, save it to Files, and choose it with Choose Export File.",
            ]
        case .soundcloud:
            [
                "Tap Import from SoundCloud and sign in on its page. Backroom reads your likes and playlists by itself and starts the import.",
                "Or export a CSV from tunemymusic.com or soundiiz.com yourself, save it to Files, and choose it with Choose Export File.",
            ]
        case .tidal:
            [
                "Tap Import from Tidal and sign in on its page. Backroom reads your favorite tracks and playlists by itself and starts the import.",
                "Or export a CSV from tunemymusic.com or soundiiz.com yourself, save it to Files, and choose it with Choose Export File.",
            ]
        case .amazonMusic:
            [
                "Tap Import from \(rawValue), sign in to \(rawValue) on TuneMyMusic's page and export your playlists to a file. Backroom catches the file and starts the import.",
                "Or export a CSV from tunemymusic.com or soundiiz.com yourself, save it to Files, and choose it with Choose Export File.",
            ]
        }
    }

    var webSite: WebImportSite? {
        switch self {
        case .spotify: .spotify
        case .appleMusic: nil
        case .youtubeMusic: .youtubeMusic
        case .soundcloud: .soundcloud
        case .tidal: .tidal
        case .deezer: .deezer
        default: .tuneMyMusic
        }
    }
    var fallbackSite: WebImportSite? { self == .spotify ? .exportify : nil }
    var readsLink: Bool { self == .spotify }
    var readsDeezerProfile: Bool { self == .deezer }
    var readsPhone: Bool { self == .appleMusic }
}

enum LibraryImportFile {
    private static let titleKeys = ["track name", "song title", "song name", "track title", "title", "song", "track", "trackname", "name"]
    private static let artistKeys = ["artist name(s)", "artist names", "artist name", "artist name 1", "artist(s)", "artists", "artist", "artistname", "creator"]
    private static let albumKeys = ["album name", "album title", "album", "albumname", "release"]
    private static let listKeys = ["playlist name", "playlist title", "playlist"]

    static func lists(_ data: Data, fileName: String) -> [ImportedList] {
        let name = listName(fileName)
        if let json = try? JSONSerialization.jsonObject(with: data) {
            return clean(fromJSON(json, name: name))
        }
        guard let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .isoLatin1) else { return [] }
        let trimmed = text.hasPrefix("\u{FEFF}") ? String(text.dropFirst()) : text
        let csv = fromCSV(trimmed, name: name)
        return clean(csv.isEmpty ? fromLines(trimmed, name: name) : csv)
    }

    static func listName(_ fileName: String) -> String {
        let base = (fileName as NSString).deletingPathExtension
        let spaced = base.replacingOccurrences(of: "_", with: " ").trimmingCharacters(in: .whitespaces)
        return spaced.isEmpty ? "Imported" : spaced
    }

    static func spotifyPlaylistID(_ link: String) -> String? {
        let text = link.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("spotify:playlist:") { return validID(String(text.dropFirst("spotify:playlist:".count))) }
        guard let url = URL(string: text), url.scheme?.lowercased() == "https" || url.scheme?.lowercased() == "http", let host = url.host?.lowercased(),
              isSpotifyHost(host) else { return nil }
        let parts = url.pathComponents.filter { $0 != "/" }
        guard let index = parts.firstIndex(of: "playlist"), index + 1 < parts.count else { return nil }
        return validID(parts[index + 1])
    }

    private static func isSpotifyHost(_ host: String) -> Bool {
        let labels = host.split(separator: ".", omittingEmptySubsequences: false)
        return labels.count >= 2 && !labels.contains { $0.isEmpty } && labels.suffix(2).joined(separator: ".") == "spotify.com"
    }

    private static func validID(_ raw: String) -> String? {
        let ok = !raw.isEmpty && raw.count <= 64 && raw.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber) }
        return ok ? raw : nil
    }

    static func rows(_ text: String) -> [[String]] {
        let firstLine = text.prefix { !$0.isNewline }
        let separator: Character = [",", ";", "\t"].max { a, b in
            firstLine.filter { $0 == a }.count < firstLine.filter { $0 == b }.count
        } ?? ","
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var quoted = false
        var chars = Array(text)
        chars.append("\n")
        var index = 0
        while index < chars.count {
            let char = chars[index]
            if quoted {
                if char == "\"" {
                    if index + 1 < chars.count, chars[index + 1] == "\"" {
                        field.append("\"")
                        index += 1
                    } else {
                        quoted = false
                    }
                } else {
                    field.append(char)
                }
            } else if char == "\"" {
                quoted = true
            } else if char == separator {
                row.append(field)
                field = ""
            } else if char.isNewline {
                row.append(field)
                field = ""
                if row.contains(where: { !$0.trimmingCharacters(in: .whitespaces).isEmpty }) { rows.append(row) }
                row = []
            } else {
                field.append(char)
            }
            index += 1
        }
        return rows
    }

    private static func column(_ header: [String], _ keys: [String]) -> Int? {
        for key in keys {
            if let index = header.firstIndex(of: key) { return index }
        }
        return nil
    }

    private static func fromCSV(_ text: String, name: String) -> [ImportedList] {
        let all = rows(text)
        guard let first = all.first else { return [] }
        let header = first.map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        guard let title = column(header, titleKeys), let artist = column(header, artistKeys) else { return [] }
        let album = column(header, albumKeys)
        let list = column(header, listKeys)
        var order: [String] = []
        var grouped: [String: [ImportedSong]] = [:]
        for row in all.dropFirst() {
            func cell(_ index: Int?) -> String? {
                guard let index, index < row.count else { return nil }
                let value = row[index].trimmingCharacters(in: .whitespaces)
                return value.isEmpty ? nil : value
            }
            guard let songTitle = cell(title), let songArtist = cell(artist) else { continue }
            let listName = cell(list) ?? name
            if grouped[listName] == nil { order.append(listName) }
            grouped[listName, default: []].append(ImportedSong(title: songTitle, artist: songArtist, album: cell(album)))
        }
        return order.map { ImportedList(name: $0, songs: grouped[$0] ?? []) }
    }

    private static func fromLines(_ text: String, name: String) -> [ImportedList] {
        let songs = text.split(whereSeparator: \.isNewline).compactMap { line -> ImportedSong? in
            let parts = line.components(separatedBy: " - ")
            guard parts.count >= 2 else { return nil }
            let artist = parts[0].trimmingCharacters(in: .whitespaces)
            let title = parts.dropFirst().joined(separator: " - ").trimmingCharacters(in: .whitespaces)
            return artist.isEmpty || title.isEmpty ? nil : ImportedSong(title: title, artist: artist)
        }
        return [ImportedList(name: name, songs: songs)]
    }

    private static func text(_ entry: [String: Any], _ keys: [String]) -> String? {
        for key in keys {
            if let value = entry[key] as? String, !value.trimmingCharacters(in: .whitespaces).isEmpty {
                return value.trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }

    private static func song(_ entry: [String: Any]) -> ImportedSong? {
        let inner = entry["track"] as? [String: Any] ?? entry
        guard let title = text(inner, ["trackName", "track", "Title", "title", "Song Name", "name", "Name"]),
              let artist = text(inner, ["artistName", "artist", "Artist", "Artist Name", "artists"]) else { return nil }
        return ImportedSong(title: title, artist: artist,
                            album: text(inner, ["albumName", "album", "Album", "Album Name"]))
    }

    private static func fromJSON(_ json: Any, name: String) -> [ImportedList] {
        if let entries = json as? [[String: Any]] {
            return [ImportedList(name: name, songs: entries.compactMap(song))]
        }
        guard let root = json as? [String: Any] else { return [] }
        var lists: [ImportedList] = []
        if let tracks = root["tracks"] as? [[String: Any]] {
            lists.append(ImportedList(name: "Liked Songs", songs: tracks.compactMap(song)))
        }
        if let playlists = root["playlists"] as? [[String: Any]] {
            for playlist in playlists {
                let items = playlist["items"] as? [[String: Any]] ?? []
                lists.append(ImportedList(name: text(playlist, ["name", "title"]) ?? name, songs: items.compactMap(song)))
            }
        }
        return lists
    }

    static func clean(_ lists: [ImportedList]) -> [ImportedList] {
        lists.compactMap { list in
            var seen = Set<String>()
            let songs = list.songs.filter { seen.insert("\($0.title.lowercased())|\($0.artist.lowercased())").inserted }
            return songs.isEmpty ? nil : ImportedList(name: list.name, songs: songs)
        }
    }
}

enum ImportMatch {
    static func best(_ song: ImportedSong, among candidates: [(title: String, artist: String)]) -> Int? {
        let title = CatalogMerge.normalizedTitle(song.title)
        let wanted = ArtistCredit(song.artist)
        let sameTitle = candidates.indices.filter { CatalogMerge.normalizedTitle(candidates[$0].title) == title }
        let credits = sameTitle.map { ($0, ArtistCredit(candidates[$0].artist)) }
        return credits.first { $0.1.whole == wanted.whole }?.0 ?? credits.first { wanted.matches($0.1) }?.0
    }
}
