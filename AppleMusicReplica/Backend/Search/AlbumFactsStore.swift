import Foundation

/// Apple's header line, notes and cover per album, kept across launches so an
/// album opens with them instantly and offline. Keyed by title + artist (not
/// the iTunes collection id) because saved rows only know the track id and
/// Apple ships the same album as several editions.
@MainActor
enum AlbumFactsStore {
    private static let defaultsKey = "AMRAlbumFacts.v2"
    private static var cache: [String: AppleSearchSuggestions.AlbumFacts] = {
        guard let data = FileDefaults.shared.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode([String: AppleSearchSuggestions.AlbumFacts].self, from: data)
        else { return [:] }
        return decoded
    }()

    static func key(title: String, artist: String) -> String {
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

    // MARK: - saved cover, applied by album identity (not by URL)

    private static func isCatalog(_ item: MediaItem) -> Bool {
        if case .catalogTrack = item.source { return true }
        return false
    }

    /// The saved page cover for this catalog row's album, if one was applied.
    private static func savedCover(for item: MediaItem) -> URL? {
        guard isCatalog(item), let album = item.albumTitle,
              let name = cache[key(title: album, artist: item.albumArtistName ?? item.artistName)]?.artworkFile
        else { return nil }
        let file = ArtworkStore.artworkFolder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    /// The row with its album's saved cover, so Now Playing, queues and
    /// playlists show it however the row got there (add-to-playlist, search).
    static func resolved(_ item: MediaItem) -> MediaItem {
        guard let cover = savedCover(for: item), item.artworkURL != cover else { return item }
        return item.withArtwork(cover)
    }

    static func resolved(_ items: [MediaItem]) -> [MediaItem] { items.map(resolved) }

    /// Download the page's cover once, remember it, and rewrite the saved rows
    /// and playlist copies of this album. Matches on album identity: stored
    /// row URLs can name a dead container, so matching URLs finds nothing.
    static func applyArtwork(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async {
        guard let remote = facts.artworkURL.flatMap(URL.init(string:)),
              let data = await ArtworkStore.fetchRemoteArtwork(from: remote),
              let file = ArtworkStore.storeSlotArtwork(data: data, key: ArtworkStore.albumKey(title: title, artist: artist), disc: 1) else { return }
        var updated = facts
        updated.artworkFile = file.lastPathComponent
        save(updated, title: title, artist: artist)
        let wanted = key(title: title, artist: artist)
        let belongs: @MainActor @Sendable (MediaItem) -> Bool = { item in
            isCatalog(item)
                && key(title: item.albumTitle ?? "", artist: item.albumArtistName ?? item.artistName) == wanted
        }
        DatabaseStore.replaceArtwork(file: file, where: belongs)
        LibraryState.shared.apply(.playlistArtwork(file: file, where: belongs))
    }
}
