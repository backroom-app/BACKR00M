import Foundation
import UIKit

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
        let saved = cache[key(title: title, artist: artist)]
        if let saved { fetchCoverIfMissing(saved, title: title, artist: artist) }
        return saved
    }

    static func needsFetch(title: String, artist: String) -> Bool {
        guard let saved = facts(title: title, artist: artist) else { return true }
        return !AlbumFactsRules.worthKeeping(notes: saved.notes, artworkURL: saved.artworkURL)
    }

    static func save(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        guard AlbumFactsRules.worthKeeping(notes: facts.notes, artworkURL: facts.artworkURL) else { return }
        write(facts, title: title, artist: artist)
        fetchCoverIfMissing(facts, title: title, artist: artist)
    }

    private static func write(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        cache[key(title: title, artist: artist)] = facts
        if let data = try? JSONEncoder().encode(cache) {
            FileDefaults.shared.set(data, forKey: defaultsKey)
        }
    }

    static func coverMissing(_ facts: AppleSearchSuggestions.AlbumFacts, fileExists: (URL) -> Bool) -> Bool {
        guard facts.artworkURL != nil else { return false }
        guard let name = facts.artworkFile else { return true }
        return !fileExists(ArtworkStore.artworkFolder.appendingPathComponent(name))
    }

    private static var coverTried: Set<String> = []

    private static func fetchCoverIfMissing(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        let wanted = key(title: title, artist: artist)
        guard !coverTried.contains(wanted),
              coverMissing(facts, fileExists: { FileManager.default.fileExists(atPath: $0.path) }) else { return }
        coverTried.insert(wanted)
        Task { await downloadCover(facts, title: title, artist: artist) }
    }

    private static func isCatalog(_ item: MediaItem) -> Bool {
        if case .catalogTrack = item.source { return true }
        return false
    }

    private static func key(for item: MediaItem, overrides: [String: DatabaseStore.TagOverride]) -> String? {
        guard isCatalog(item), !hasOwnCover(item, overrides: overrides), let album = item.albumTitle else { return nil }
        return key(title: album, artist: item.coverArtist)
    }

    static func hasOwnCover(_ item: MediaItem, overrides: [String: DatabaseStore.TagOverride]) -> Bool {
        overrides[DatabaseStore.overrideKey(for: item)]?.customArtworkPath?.isEmpty == false
    }

    private static func savedCover(for item: MediaItem, overrides: [String: DatabaseStore.TagOverride]) -> URL? {
        guard let name = key(for: item, overrides: overrides).flatMap({ cache[$0]?.artworkFile }) else { return nil }
        let file = ArtworkStore.artworkFolder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    static func resolved(_ item: MediaItem) -> MediaItem {
        resolved(item, overrides: DatabaseStore.loadTagOverrides())
    }

    static func resolved(_ items: [MediaItem]) -> [MediaItem] {
        let overrides = DatabaseStore.loadTagOverrides()
        return items.map { resolved($0, overrides: overrides) }
    }

    private static func resolved(_ item: MediaItem, overrides: [String: DatabaseStore.TagOverride]) -> MediaItem {
        guard let cover = savedCover(for: item, overrides: overrides), item.artworkURL != cover else { return item }
        return item.withArtwork(cover)
    }

    static func applyArtwork(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async {
        fetchCoverIfMissing(facts, title: title, artist: artist)
    }

    private static let maxCoverBytes = 20 * 1024 * 1024

    private static func downloadCover(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async {
        guard let remote = facts.artworkURL.flatMap(URL.init(string:)), AddressCheck.isAppleArtwork(remote),
              let data = await ArtworkStore.fetchRemoteArtwork(from: remote),
              data.count <= maxCoverBytes, UIImage(data: data) != nil else { return }
        let slot = ArtworkStore.albumKey(title: title, artist: artist)
        guard let file = await Work.background(.utility, { ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: 1) })
        else { return }
        var updated = facts
        updated.artworkFile = file.lastPathComponent
        write(updated, title: title, artist: artist)
        let wanted = key(title: title, artist: artist)
        let overrides = DatabaseStore.loadTagOverrides()
        let belongs: @MainActor @Sendable (MediaItem) -> Bool = { item in key(for: item, overrides: overrides) == wanted }
        DatabaseStore.replaceArtwork(file: file, where: belongs)
        LibraryState.shared.apply(.playlistArtwork(file: file, where: belongs))
    }
}
