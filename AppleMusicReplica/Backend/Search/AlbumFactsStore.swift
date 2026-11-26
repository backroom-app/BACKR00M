import Foundation

@MainActor
enum AlbumFactsStore {
    private static let defaultsKey = "AMRAlbumFacts.v2"
    private static var cache: [String: AppleSearchSuggestions.AlbumFacts] = {
        guard let data = FileDefaults.shared.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode([String: AppleSearchSuggestions.AlbumFacts].self, from: data)
        else { return [:] }
        return decoded
    }()

    private static func key(title: String, artist: String) -> String {
        "\(title.lowercased())|\(artist.lowercased())"
    }

    static func facts(title: String, artist: String) -> AppleSearchSuggestions.AlbumFacts? {
        cache[key(title: title, artist: artist)]
    }

    static func save(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        cache[key(title: title, artist: artist)] = facts
        if let data = try? JSONEncoder().encode(cache) {
            FileDefaults.shared.set(data, forKey: defaultsKey)
        }
    }

    private static func isCatalog(_ item: MediaItem) -> Bool {
        if case .catalogTrack = item.source { return true }
        return false
    }

    private static func key(for item: MediaItem) -> String? {
        guard isCatalog(item), let album = item.albumTitle else { return nil }
        return key(title: album, artist: item.albumArtistName ?? item.artistName)
    }

    static func hasOwnCover(_ item: MediaItem, overrides: [String: DatabaseStore.TagOverride]) -> Bool {
        false
    }

    private static func savedCover(for item: MediaItem) -> URL? {
        guard let name = key(for: item).flatMap({ cache[$0]?.artworkFile }) else { return nil }
        let file = ArtworkStore.artworkFolder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    static func resolved(_ item: MediaItem) -> MediaItem {
        guard let cover = savedCover(for: item), item.artworkURL != cover else { return item }
        return item.withArtwork(cover)
    }

    static func resolved(_ items: [MediaItem]) -> [MediaItem] { items.map(resolved) }

    static func applyArtwork(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async {
        guard let remote = facts.artworkURL.flatMap(URL.init(string:)),
              let data = await ArtworkStore.fetchRemoteArtwork(from: remote) else { return }
        let slot = ArtworkStore.albumKey(title: title, artist: artist)
        guard let file = await Work.background(.utility, { ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: 1) })
        else { return }
        var updated = facts
        updated.artworkFile = file.lastPathComponent
        save(updated, title: title, artist: artist)
        let wanted = key(title: title, artist: artist)
        let belongs: @MainActor @Sendable (MediaItem) -> Bool = { item in key(for: item) == wanted }
        DatabaseStore.replaceArtwork(file: file, where: belongs)
        LibraryState.shared.apply(.playlistArtwork(file: file, where: belongs))
    }
}
