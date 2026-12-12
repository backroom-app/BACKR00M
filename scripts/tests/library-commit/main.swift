import Foundation

let writer = LibraryWriter(tags: { _ in }, downloadTags: { _, _ in }, merge: { _, _, _ in }, favorite: { _, _ in }, remember: { _ in },
                           unmerge: { _ in }, removePlaylistItem: { _, _ in }, playlistArtwork: { _, _ in },
                           renamePlaylist: { _, _ in }, deletePlaylist: { _ in }, reorderPlaylist: { _, _ in },
                           createPlaylist: { _, _ in }, addToPlaylist: { _, _ in }, moveBetweenPlaylists: { _, _, _ in },
                           playlistHistory: { _ in false }, restoreRows: { _ in }, deleteRows: { _ in }, missingSongs: { [] }, override: { _ in nil }, reload: {}, moveFavorites: { _, _ in }, files: .unused)

let songIDs = [
    "local./var/mobile/Containers/Data/Application/A/Documents/Q/01.mp3",
    "local./private/var/mobile/Containers/Data/Application/B/Documents/Q/01.mp3",
    "local./private/var/mobile/Containers/Data/Application/A/Documents/Q/02.mp3",
    "local./var/m/03.mp3", "local./private/var/m/03.mp3", "local./private/var/m/04.mp3",
    "apple.1", "apple.2", "tracker.s.3", "local./private/var/m/05.mp3", "local./private/var/m/06.mp3",
]
let titles = ["Alpha", "Beta", "Gamma", "Delta"]
let covers: [URL?] = [nil, URL(string: "https://example.com/1.jpg"), URL(fileURLWithPath: "/private/var/m/Artwork/2.jpg")]

func song(_ id: String, album: String) -> MediaItem {
    MediaItem(id: id, title: "Song \(id.suffix(6))", artistName: "Artist", albumTitle: album, albumArtistName: nil,
              duration: nil, artworkURL: covers.randomElement()!,
              source: id.hasPrefix("local.") ? .localFile(fileURL: URL(fileURLWithPath: String(id.dropFirst(6))))
                  : .moduleTrack(moduleID: "m", trackID: id),
              trackNumber: Int.random(in: 1...4))
}

func randomList() -> [LocalAlbum] {
    var pool = songIDs.shuffled()
    pool.removeLast(Int.random(in: 0...4))
    var byAlbum: [String: [MediaItem]] = [:]
    for id in pool {
        let title = titles.randomElement()!
        byAlbum[title, default: []].append(song(id, album: title))
    }
    return byAlbum.keys.shuffled().map { title in
        LocalAlbum(id: "album.\(title.lowercased())", title: title, artistName: "Artist",
                   artworkURL: covers.randomElement()!, tracks: byAlbum[title]!)
    }
}

func tweaked(_ list: [LocalAlbum]) -> [LocalAlbum] {
    guard !list.isEmpty else { return list }
    var list = list
    let i = Int.random(in: 0..<list.count)
    switch Int.random(in: 0..<4) {
    case 0: list[i] = list[i].replacing(artworkURL: covers.randomElement()!)
    case 1: list.swapAt(i, Int.random(in: 0..<list.count))
    case 2: list[i] = list[i].replacing(tracks: list[i].tracks.shuffled())
    default: break
    }
    return list
}

@MainActor
func difference(_ now: LibraryState, _ before: LibraryStateBefore) -> String? {
    if now.albumIDs != before.albumIDs { return "album order \(now.albumIDs) vs \(before.albumIDs)" }
    if now.albums != before.albums { return "albums" }
    if now.songs != before.songs { return "songs" }
    if now.kept != before.kept { return "kept songs" }
    if now.versions != before.versions { return "album versions \(now.versions) vs \(before.versions)" }
    if now.listVersion != before.listVersion { return "list version \(now.listVersion) vs \(before.listVersion)" }
    if now.contentVersion != before.contentVersion { return "content version \(now.contentVersion) vs \(before.contentVersion)" }
    if now.renamed != before.renamed { return "renamed albums" }
    let a = now.favoriteSongs.map(\.id), b = before.favoriteSongs.map(\.id)
    if a != b { return "favorite songs \(a) vs \(b)" }
    return nil
}

var failures = 0
var steps = 0
for run in 0..<400 {
    let now = LibraryState(writer: writer)
    let before = LibraryStateBefore(writer: writer)
    var last = randomList()
    var log: [String] = []
    for _ in 0..<40 {
        let change: LibraryChange
        switch Int.random(in: 0..<21) {
        case 0..<5:
            last = randomList()
            change = .albums(last)
            log.append("albums")
        case 5..<10:
            last = tweaked(last)
            change = .albums(last)
            log.append("albums tweaked")
        case 10..<12:
            change = .cover(albumID: now.albumIDs.randomElement() ?? "album.none", covers.randomElement()!)
            log.append("cover")
        case 12:
            let id = songIDs.randomElement()!
            change = .tags([id: DatabaseStore.TagOverride(title: "Edited \(Int.random(in: 0..<3))")])
            log.append("retitle")
        case 13:
            let id = songIDs.randomElement()!
            change = .tags([id: DatabaseStore.TagOverride(albumTitle: titles.randomElement()!)])
            log.append("move song")
        case 14:
            change = .merge(albumIDs: Array(now.albumIDs.shuffled().prefix(2)), title: titles.randomElement()!, artist: nil)
            log.append("merge")
        case 15..<18:
            change = .favorite(song(songIDs.randomElement()!, album: titles.randomElement()!), Bool.random())
            log.append("favorite")
        case 18:
            change = .favoriteToggled(song(songIDs.randomElement()!, album: titles.randomElement()!))
            log.append("star tap")
        default:
            let picked = songIDs.shuffled().prefix(Int.random(in: 0...8))
            let ordered = picked.prefix(Int.random(in: 0...picked.count))
            change = .mirrored(.favorites(Set(picked.map(FavoritesStore.stableKey)), kept: ordered.map { song($0, album: "Kept") }))
            log.append("favorites")
        }
        now.apply(change)
        before.apply(change)
        steps += 1
        if let diff = difference(now, before) {
            print("FAIL run \(run): after \(log.joined(separator: ", ")) the library state differs from before the commit change: \(diff)")
            failures += 1
            break
        }
    }
    if failures > 3 { break }
}
if failures == 0 { print("library commit: \(steps) changes leave the same library state as before") }
exit(failures == 0 ? 0 : 1)
