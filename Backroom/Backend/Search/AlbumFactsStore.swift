import Foundation
import UIKit

@MainActor
enum AlbumFactsStore {
    typealias Saved = [String: AppleSearchSuggestions.AlbumFacts]

    private nonisolated static let settingsKey = "AMRAlbumFacts.v2"
    nonisolated static let file = SavedFile<Saved>("Album Facts.json", format: .json)
    private nonisolated static let moved: Void = moveFromSettings()

    nonisolated static func all() -> Saved {
        _ = moved
        return file.value ?? [:]
    }

    nonisolated static func moveFromSettings(file: SavedFile<Saved> = AlbumFactsStore.file, defaults: FileDefaults = .shared) {
        guard let old = defaults.data(forKey: settingsKey) else { return }
        if FileManager.default.fileExists(atPath: file.url.path) {
            guard file.value != nil else { return }
        } else {
            guard file.value == nil, let facts = try? JSONDecoder().decode(Saved.self, from: old) else { return }
            file.update(default: facts) { _ in }
            #if DEBUG
            SavedMoveLog.log(settingsKey, file.url.lastPathComponent, ok: true)
            #endif
        }
        Work.io.write {
            guard FileManager.default.fileExists(atPath: file.url.path) else { return }
            defaults.removeObject(forKey: settingsKey)
        }
    }

    private static func key(title: String, artist: String) -> String {
        "\(title.lowercased())|\(artist.lowercased())"
    }

    static func facts(title: String, artist: String) -> AppleSearchSuggestions.AlbumFacts? {
        let saved = all()[key(title: title, artist: artist)]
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
        _ = moved
        let wanted = key(title: title, artist: artist)
        file.update(default: [:]) { $0[wanted] = facts }
    }

    static func coverMissing(_ facts: AppleSearchSuggestions.AlbumFacts, fileExists: (URL) -> Bool) -> Bool {
        guard facts.artworkURL != nil else { return false }
        guard let name = facts.artworkFile else { return true }
        return !fileExists(ArtworkStore.artworkFolder.appendingPathComponent(name))
    }

    private static var coverMisses = CoverMisses()

    private static func fetchCoverIfMissing(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        let wanted = key(title: title, artist: artist)
        guard coverMisses.mayTry(wanted, now: Date()),
              coverMissing(facts, fileExists: { FileManager.default.fileExists(atPath: $0.path) }) else { return }
        coverMisses.missed(wanted, now: Date())
        Task {
            if await downloadCover(facts, title: title, artist: artist) { coverMisses.found(wanted) }
        }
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

    private static func savedCover(for item: MediaItem, overrides: [String: DatabaseStore.TagOverride], saved: Saved) -> URL? {
        guard let name = key(for: item, overrides: overrides).flatMap({ saved[$0]?.artworkFile }) else { return nil }
        let file = ArtworkStore.artworkFolder.appendingPathComponent(name)
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
    }

    static func resolved(_ item: MediaItem) -> MediaItem {
        resolved(item, overrides: DatabaseStore.loadTagOverrides(), saved: all())
    }

    static func resolved(_ items: [MediaItem]) -> [MediaItem] {
        let overrides = DatabaseStore.loadTagOverrides()
        let saved = all()
        return items.map { resolved($0, overrides: overrides, saved: saved) }
    }

    private static func resolved(_ item: MediaItem, overrides: [String: DatabaseStore.TagOverride], saved: Saved) -> MediaItem {
        guard let cover = savedCover(for: item, overrides: overrides, saved: saved), item.artworkURL != cover else { return item }
        return item.withArtwork(cover)
    }

    static func applyArtwork(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async {
        fetchCoverIfMissing(facts, title: title, artist: artist)
    }

    static func catalogTrackID(of album: LocalAlbum) -> String? {
        album.tracks.lazy.compactMap { track -> String? in
            if case .catalogTrack("itunes", let id, _) = track.source { return id }
            return nil
        }.first
    }

    static func fetch(for album: LocalAlbum) async -> AppleSearchSuggestions.AlbumFacts? {
        guard let id = catalogTrackID(of: album), needsFetch(title: album.title, artist: album.artistName),
              let fetched = await AppleSearchSuggestions.shared.albumFacts(forTrackID: id),
              !Task.isCancelled else { return nil }
        save(fetched, title: album.title, artist: album.artistName)
        await applyArtwork(fetched, title: album.title, artist: album.artistName)
        return fetched
    }

    private static var factsMisses = CoverMisses()

    static func fillCover(of album: LocalAlbum) async {
        let wanted = key(title: album.title, artist: album.artistName)
        guard album.artworkURL == nil, catalogTrackID(of: album) != nil, factsMisses.mayTry(wanted, now: Date()) else { return }
        factsMisses.missed(wanted, now: Date())
        if await fetch(for: album) != nil { factsMisses.found(wanted) }
    }

    private static func downloadCover(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async -> Bool {
        guard let remote = facts.artworkURL.flatMap(URL.init(string:)), AddressCheck.isAppleArtwork(remote),
              let data = await ArtworkStore.fetchRemoteArtwork(from: remote) else { return false }
        let slot = ArtworkStore.albumKey(title: title, artist: artist)
        guard let file = await Work.background(.utility, { ArtworkStore.storeSlotArtwork(data: data, key: slot, disc: 1) })
        else { return false }
        var updated = facts
        updated.artworkFile = file.lastPathComponent
        write(updated, title: title, artist: artist)
        let wanted = key(title: title, artist: artist)
        let overrides = DatabaseStore.loadTagOverrides()
        let belongs: @MainActor @Sendable (MediaItem) -> Bool = { item in key(for: item, overrides: overrides) == wanted }
        DatabaseStore.replaceArtwork(file: file, where: belongs)
        LibraryState.shared.apply(.playlistArtwork(file: file, where: belongs))
        return true
    }
}
