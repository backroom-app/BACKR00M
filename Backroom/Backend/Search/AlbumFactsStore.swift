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

    static func coverMissing(_ facts: AppleSearchSuggestions.AlbumFacts, saved: (String) -> URL?) -> Bool {
        guard facts.artworkURL != nil else { return false }
        guard let name = facts.artworkFile else { return true }
        return saved(name) == nil
    }

    private static var coverMisses = CacheMisses()

    private static func fetchCoverIfMissing(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) {
        let wanted = key(title: title, artist: artist)
        guard coverMisses.mayTry(wanted, now: Date()),
              coverMissing(facts, saved: Covers.savedCover(named:)) else { return }
        coverMisses.missed(wanted, now: Date())
        Task {
            if await downloadCover(facts, title: title, artist: artist) { coverMisses.found(wanted) }
        }
    }

    private static func isCatalog(_ item: MediaItem) -> Bool {
        if case .catalogTrack = item.source { return true }
        return false
    }

    private static func key(for item: MediaItem) -> String? {
        guard isCatalog(item), !hasOwnCover(item), let album = item.albumTitle else { return nil }
        return key(title: album, artist: item.coverArtist)
    }

    static func hasOwnCover(_ item: MediaItem) -> Bool {
        hasOwnCover(override: LibraryState.shared.override(for: item))
    }

    static func hasOwnCover(override: DatabaseStore.TagOverride?) -> Bool {
        override?.customArtworkPath?.isEmpty == false
    }

    private static func savedCover(for item: MediaItem, saved: Saved) -> URL? {
        guard let name = key(for: item).flatMap({ saved[$0]?.artworkFile }) else { return nil }
        return Covers.savedCover(named: name)
    }

    static func resolved(_ item: MediaItem) -> MediaItem {
        resolved(item, saved: all())
    }

    static func resolved(_ items: [MediaItem]) -> [MediaItem] {
        let saved = all()
        return items.map { resolved($0, saved: saved) }
    }

    private static func resolved(_ item: MediaItem, saved: Saved) -> MediaItem {
        guard let cover = savedCover(for: item, saved: saved), item.artworkURL != cover else { return item }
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
        guard needsFetch(title: album.title, artist: album.artistName) else { return nil }
        var apple: AppleSearchSuggestions.AlbumFacts?
        if let id = catalogTrackID(of: album) {
            apple = await AppleSearchSuggestions.shared.albumFacts(forTrackID: id)
        } else if let albumID = await AnimatedArtworkService.shared.appleAlbumID(album: album.title, artist: album.artistName) {
            apple = await AppleSearchSuggestions.shared.albumFacts(albumID: albumID)
        }
        guard !Task.isCancelled else { return nil }
        var fetched = apple ?? AppleSearchSuggestions.AlbumFacts()
        if let pick = await DescriptionLookup.album(title: album.title, artist: album.artistName, apple: fetched.notes) {
            fetched.notes = pick.text
        }
        guard !Task.isCancelled, apple != nil || fetched.notes != nil else { return nil }
        save(fetched, title: album.title, artist: album.artistName)
        await applyArtwork(fetched, title: album.title, artist: album.artistName)
        return fetched
    }

    private static var factsMisses = CacheMisses()

    static func fillCover(of album: LocalAlbum) async {
        let wanted = key(title: album.title, artist: album.artistName)
        guard album.artworkURL == nil, catalogTrackID(of: album) != nil, factsMisses.mayTry(wanted, now: Date()) else { return }
        factsMisses.missed(wanted, now: Date())
        if await fetch(for: album) != nil { factsMisses.found(wanted) }
    }

    private static func downloadCover(_ facts: AppleSearchSuggestions.AlbumFacts, title: String, artist: String) async -> Bool {
        guard let remote = facts.artworkURL.flatMap(URL.init(string:)), AddressCheck.isAppleArtwork(remote),
              let file = await Covers.keep(from: remote, album: Covers.albumKey(title: title, artist: artist), disc: 1)
        else { return false }
        var updated = facts
        updated.artworkFile = file.lastPathComponent
        write(updated, title: title, artist: artist)
        let wanted = key(title: title, artist: artist)
        LibraryState.shared.apply(.catalogCover(file: file, where: { key(for: $0) == wanted }))
        return true
    }
}
