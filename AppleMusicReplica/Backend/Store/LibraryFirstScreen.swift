import Foundation

struct LibraryFirstScreen: Codable, Sendable, Equatable {
    static let currentVersion = 2

    struct Tile: Codable, Sendable, Equatable {
        let id: String
        let title: String
        let artist: String
        let artwork: String?
        let year: Int?
    }

    let version: Int
    let tiles: [Tile]
    let recent: [Int]

    init(albums: [LocalAlbum], home: String = NSHomeDirectory()) {
        version = Self.currentVersion
        tiles = albums.map {
            Tile(id: $0.id, title: $0.title, artist: $0.artistName,
                 artwork: Self.artworkKey($0.artworkURL, home: home), year: $0.year)
        }
        recent = MediaLibrary.recentIndices(albums)
    }

    func shelf(home: String = NSHomeDirectory()) -> (albums: [LocalAlbum], recent: [LocalAlbum])? {
        guard version == Self.currentVersion, !tiles.isEmpty,
              recent.count == tiles.count, Set(recent) == Set(tiles.indices) else { return nil }
        let albums = tiles.map {
            LocalAlbum(id: $0.id, title: $0.title, artistName: $0.artist,
                       artworkURL: Self.artworkURL($0.artwork, home: home), tracks: [], shelfYear: $0.year)
        }
        return (albums, recent.map { albums[$0] })
    }

    static func artworkKey(_ url: URL?, home: String) -> String? {
        guard let url else { return nil }
        guard url.isFileURL else { return url.absoluteString }
        let path = url.path
        for (base, mark) in Self.homeMarks(home) where path.hasPrefix(base + "/") {
            return mark + path.dropFirst(base.count + 1)
        }
        return url.absoluteString
    }

    static func artworkURL(_ key: String?, home: String) -> URL? {
        guard let key else { return nil }
        for (base, mark) in Self.homeMarks(home) where key.hasPrefix(mark) {
            return URL(fileURLWithPath: base + "/" + key.dropFirst(mark.count), isDirectory: false)
        }
        return URL(string: key)
    }

    private static func homeMarks(_ home: String) -> [(base: String, mark: String)] {
        [("/private" + home, "~private/"), (home, "~/")]
    }

    private static var folder: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("LibraryFirstScreen", isDirectory: true)
    }

    static let file = SavedFile<LibraryFirstScreen>(
        url: folder.appendingPathComponent("Library First Screen.json"),
        backupURL: folder.appendingPathComponent("backup", isDirectory: true)
            .appendingPathComponent("Library First Screen.json"),
        format: .json)

    static func saved() -> (albums: [LocalAlbum], recent: [LocalAlbum])? {
        file.value?.shelf()
    }

    static func save(albums: [LocalAlbum], to target: SavedFile<LibraryFirstScreen> = file) {
        Work.io.write {
            let next = LibraryFirstScreen(albums: albums)
            guard target.value != next else { return }
            target.save(next)
        }
    }
}
