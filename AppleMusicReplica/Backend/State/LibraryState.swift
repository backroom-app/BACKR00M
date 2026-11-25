import Foundation
import Observation

enum LibraryChange: Sendable {
    case albums([LocalAlbum])
    case tags([String: DatabaseStore.TagOverride?])
    case merge(albumIDs: [String], title: String, artist: String?)
    case unmerge(recordID: String)
    case playlistItemRemoved(itemID: String, playlistID: UUID)
    case playlistArtwork(file: URL, where: @MainActor @Sendable (MediaItem) -> Bool)
    case cover(albumID: String, URL?)
    case favorite(MediaItem, Bool)
    case favorites(Set<String>, kept: [MediaItem])
    case remember([MediaItem])
    case playlist(UserPlaylist)
    case playlistDeleted(String)
    case playlists([UserPlaylist])
    case download(String, OfflineDownloadManager.JobProgress?)
    case downloads([String: OfflineDownloadManager.JobProgress])
    case queue([MediaItem], position: Int)
    case refreshed
    case downloadBatchFinished
    case albumIndexChanged
}

struct LibraryWriter: Sendable {
    var tags: @Sendable ([(MediaItem, DatabaseStore.TagOverride?)]) -> Void
    var merge: @Sendable ([LocalAlbum], String, String?) -> Void
    var favorite: @MainActor @Sendable (MediaItem, Bool) -> Void
    var remember: @MainActor @Sendable ([MediaItem]) -> Void = { _ in }
    var unmerge: @Sendable (String) -> Void = { _ in }
    var removePlaylistItem: @MainActor @Sendable (String, UUID) -> Void = { _, _ in }
    var playlistArtwork: @MainActor @Sendable (URL, @MainActor @Sendable (MediaItem) -> Bool) -> Void = { _, _ in }

    static func settled() async { await Work.io.flush() }

    static let disk = LibraryWriter(
        tags: { edits in
            var keyed: [String: DatabaseStore.TagOverride?] = [:]
            for (item, override) in edits { keyed[DatabaseStore.overrideKey(for: item)] = .some(override) }
            DatabaseStore.writeTagOverridesFile(keyed)
            Work.io.write { DatabaseStore.applyOverridesToEntriesAndPersist() }
        },
        merge: { albums, title, artist in
            Work.io.write { DatabaseStore.mergeAlbums(albums, intoTitle: title, albumArtist: artist) }
        },
        favorite: { item, on in
            let store = FavoritesStore.shared
            if store.isFavorite(songID: item.id) != on { store.toggle(item) }
        },
        remember: { items in FavoritesStore.shared.remember(items) },
        unmerge: { recordID in
            Work.io.write { DatabaseStore.unmergeAlbums(recordID: recordID) }
        },
        removePlaylistItem: { itemID, playlistID in
            PlaylistStore.shared.remove(itemID: itemID, from: playlistID)
        },
        playlistArtwork: { file, match in
            PlaylistStore.shared.replaceArtwork(file: file, where: match)
        })

    static let memoryOnly = LibraryWriter(tags: { _ in }, merge: { _, _, _ in }, favorite: { _, _ in })
}


@MainActor
@Observable
final class LibraryState {
    static let shared = LibraryState(writer: .disk)

    private(set) var albumIDs: [String] = []
    private(set) var albums: [String: LocalAlbum] = [:]
    private(set) var songs: [String: MediaItem] = [:]
    private(set) var kept: [String: MediaItem] = [:]
    private(set) var versions: [String: Int] = [:]
    private(set) var listVersion = 0
    private(set) var renamed: [String: String] = [:]
    private(set) var favorites: Set<String> = []
    private(set) var favoriteOrder: [String] = []
    private(set) var playlistIDs: [String] = []
    private(set) var playlistNames: [String: String] = [:]
    private(set) var playlists: [String: [String]] = [:]
    private(set) var downloads: [String: OfflineDownloadManager.JobProgress] = [:]
    private(set) var queue: [String] = []
    private(set) var queuePosition = 0
    private(set) var refreshes = 0
    private(set) var downloadBatches = 0
    private(set) var albumIndexes = 0

    @ObservationIgnored private var albumOfSong: [String: String] = [:]
    @ObservationIgnored private let writer: LibraryWriter
    #if DEBUG
    @ObservationIgnored private var launchLogged = false
    #endif

    init(writer: LibraryWriter) {
        self.writer = writer
    }

    func resolve(_ albumID: String) -> String {
        var id = albumID
        var seen: Set<String> = [id]
        while albums[id] == nil, let next = renamed[id], seen.insert(next).inserted {
            id = next
        }
        return id
    }

    func album(_ id: String) -> LocalAlbum? {
        albums[resolve(id)]
    }

    func song(_ id: String) -> MediaItem? {
        songs[id] ?? kept[id]
    }

    func version(of albumID: String) -> Int {
        versions[resolve(albumID)] ?? 0
    }

    var contentVersion: Int {
        var hasher = Hasher()
        hasher.combine(listVersion)
        hasher.combine(versions.values.reduce(0, +))
        return hasher.finalize()
    }

    func isFavorite(_ songID: String) -> Bool {
        favorites.contains(FavoritesStore.stableKey(songID))
    }

    var favoriteSongs: [MediaItem] {
        var listed = Set<String>()
        var result: [MediaItem] = []
        for id in favoriteOrder where isFavorite(id) {
            guard let item = song(id), listed.insert(item.id).inserted else { continue }
            result.append(item)
        }
        guard result.count < favorites.count else { return result }
        for album in albumIDs.compactMap({ albums[$0] }) {
            for track in album.tracks where isFavorite(track.id) && !listed.contains(track.id) {
                listed.insert(track.id)
                result.append(songs[track.id] ?? track)
            }
        }
        return result
    }

    func playlistSongs(_ id: String) -> [MediaItem] {
        (playlists[id] ?? []).compactMap(song)
    }

    func download(_ songID: String) -> OfflineDownloadManager.JobProgress? {
        downloads[songID]
    }

    var nowPlaying: MediaItem? {
        queue.indices.contains(queuePosition) ? song(queue[queuePosition]) : nil
    }

    func apply(_ change: LibraryChange) {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
            if ms >= 2 {
                let name = String(describing: change).prefix { $0 != "(" }
                TouchLog.log("state apply \(name) \(ms)ms")
            }
        }
        #endif
        report(change)
        switch change {
        case .albums(let next):
            replaceAll(with: next)
        case .tags(let edits):
            applyTags(edits)
        case .merge(let ids, let title, let artist):
            applyMerge(ids, title: title, artist: artist)
        case .unmerge(let recordID):
            writer.unmerge(recordID)
        case .playlistItemRemoved(let itemID, let playlistID):
            writer.removePlaylistItem(itemID, playlistID)
        case .playlistArtwork(let file, let match):
            writer.playlistArtwork(file, match)
        case .cover(let id, let url):
            applyCover(resolve(id), url)
        case .favorite(let item, let on):
            keep([item])
            let key = FavoritesStore.stableKey(item.id)
            favoriteOrder.removeAll { FavoritesStore.stableKey($0) == key }
            if on {
                favorites.insert(key)
                favoriteOrder.insert(item.id, at: 0)
            } else {
                favorites.remove(key)
            }
            writer.favorite(item, on)
        case .favorites(let keys, let items):
            keep(items)
            if favorites != keys { favorites = keys }
            let order = items.map(\.id)
            if favoriteOrder != order { favoriteOrder = order }
        case .remember(let items):
            writer.remember(items)
        case .playlist(let playlist):
            store(playlist)
        case .playlistDeleted(let id):
            playlists[id] = nil
            playlistNames[id] = nil
            playlistIDs.removeAll { $0 == id }
        case .playlists(let all):
            for playlist in all { store(playlist) }
            let ids = all.map(\.id.uuidString)
            for id in playlistIDs where !ids.contains(id) {
                playlists[id] = nil
                playlistNames[id] = nil
            }
            if playlistIDs != ids { playlistIDs = ids }
        case .download(let id, let progress):
            if downloads[id] != progress { downloads[id] = progress }
        case .downloads(let all):
            if downloads != all { downloads = all }
        case .queue(let items, let position):
            keep(items)
            let ids = items.map(\.id)
            if queue != ids { queue = ids }
            if queuePosition != position { queuePosition = position }
        case .refreshed:
            refreshes += 1
        case .downloadBatchFinished:
            downloadBatches += 1
        case .albumIndexChanged:
            albumIndexes += 1
        }
    }

    private func report(_ change: LibraryChange) {
        let note = { (tag: String, subject: ActivitySubject, detail: String?) in
            Activity.note(.library, tag, subject, detail: detail)
        }
        switch change {
        case .albums(let next):
            note("Album list updated", .text(""), "\(next.count) albums")
        case .tags(let edits):
            let one = edits.count == 1 ? edits.keys.first.flatMap { song($0)?.title } : nil
            note("Editing tags for", .text(one ?? "\(edits.count) songs"), nil)
        case .merge(_, let title, _):
            note("Merging", .text(title), nil)
        case .unmerge:
            note("Unmerging an album", .text(""), nil)
        case .playlistItemRemoved(_, let playlistID):
            note("Removing a song from", .text(playlistNames[playlistID.uuidString] ?? "a playlist"), nil)
        case .playlistArtwork(let file, _):
            note("Playlist artwork", .url(file), nil)
        case .cover(let id, _):
            note("New cover for", .text(album(id)?.title ?? "an album"), nil)
        case .favorite(let item, let on):
            note(on ? "Favorite" : "Unfavorite", .text(item.title), nil)
        case .playlist(let playlist):
            let id = playlist.id.uuidString
            guard playlistNames[id] != playlist.name || playlists[id] != playlist.items.map(\.id) else { return }
            note("Playlist", .text(playlist.name), "\(playlist.items.count) songs")
        case .playlistDeleted(let id):
            note("Deleting playlist", .text(playlistNames[id] ?? ""), nil)
        case .queue(let items, _):
            guard queue.count != items.count || queue != items.map(\.id) else { return }
            note("Queue", .text("\(items.count) songs"), nil)
        case .downloadBatchFinished:
            note("Download batch finished", .text(""), nil)
        case .albumIndexChanged:
            note("Album index changed", .text(""), nil)
        case .favorites, .remember, .playlists, .download, .downloads, .refreshed:
            break
        }
    }

    enum Signal: Sendable { case refreshed, albumIndexChanged }

    func watch(_ signal: Signal, _ action: @escaping @MainActor () -> Bool) {
        withObservationTracking {
            switch signal {
            case .refreshed: _ = refreshes
            case .albumIndexChanged: _ = albumIndexes
            }
        } onChange: {
            Task { @MainActor in
                if action() {
                #if DEBUG
                TouchLog.log("state watch fired \(signal)")
                #endif
                self.watch(signal, action)
            } else {
                #if DEBUG
                TouchLog.log("state watch stopped \(signal)")
                #endif
            }
            }
        }
    }

    private func keep(_ items: [MediaItem]) {
        for item in items where songs[item.id] == nil && kept[item.id] != item {
            kept[item.id] = item
        }
    }

    private func store(_ playlist: UserPlaylist) {
        let id = playlist.id.uuidString
        keep(playlist.items)
        let ids = playlist.items.map(\.id)
        if playlists[id] != ids { playlists[id] = ids }
        if playlistNames[id] != playlist.name { playlistNames[id] = playlist.name }
        if !playlistIDs.contains(id) { playlistIDs.append(id) }
    }

    private func applyTags(_ edits: [String: DatabaseStore.TagOverride?]) {
        let written = edits.compactMap { id, override in song(id).map { ($0, override) } }
        if !written.isEmpty { writer.tags(written) }
        retag(edits.compactMapValues { $0 })
    }

    private func applyMerge(_ ids: [String], title: String, artist: String?) {
        let sources = ids.compactMap(album)
        guard !sources.isEmpty else { return }
        writer.merge(sources, title, artist)
        var edits: [String: DatabaseStore.TagOverride] = [:]
        for track in sources.flatMap(\.tracks) {
            edits[track.id] = DatabaseStore.TagOverride(albumTitle: title, albumArtistName: artist)
        }
        retag(edits)
    }

    private func applyCover(_ id: String, _ url: URL?) {
        guard let album = albums[id] else { return }
        let tracks = album.tracks.map { track -> MediaItem in
            var track = songs[track.id] ?? track
            track.artworkURL = url
            return track
        }
        var next = albums
        next[id] = LocalAlbum(id: album.id, title: album.title, artistName: album.artistName,
                              artworkURL: url, tracks: tracks)
        commit(next, order: albumIDs)
    }

    private func retag(_ edits: [String: DatabaseStore.TagOverride]) {
        var touched: Set<String> = []
        for (songID, override) in edits {
            guard let old = songs[songID] else { continue }
            let new = DatabaseStore.applyingFields(override, to: old)
            guard new != old else { continue }
            songs[songID] = new
            if let owner = albumOfSong[songID] { touched.insert(owner) }
        }
        if !touched.isEmpty { regroup(touched) }
    }

    private func currentTracks(of ids: Set<String>) -> [MediaItem] {
        ids.flatMap { id in albums[id]?.tracks.map { songs[$0.id] ?? $0 } ?? [] }
    }

    private func regroup(_ ids: Set<String>) {
        var affected = ids
        var rebuilt = MediaLibrary.group(intoAlbums: currentTracks(of: affected))
        let joined = Set(rebuilt.map(\.id)).subtracting(affected).filter { albums[$0] != nil }
        if !joined.isEmpty {
            affected.formUnion(joined)
            rebuilt = MediaLibrary.group(intoAlbums: currentTracks(of: affected))
        }
        var next = albums
        for id in affected { next[id] = nil }
        for album in rebuilt { next[album.id] = album }
        var order = albumIDs.filter { next[$0] != nil }
        for album in rebuilt where !order.contains(album.id) {
            let at = order.firstIndex { id in
                next[id].map { album.title.localizedCaseInsensitiveCompare($0.title) == .orderedAscending } ?? false
            } ?? order.endIndex
            order.insert(album.id, at: at)
        }
        commit(next, order: order)
    }

    private func replaceAll(with list: [LocalAlbum]) {
        var next: [String: LocalAlbum] = [:]
        var order: [String] = []
        for album in list where next.updateValue(album, forKey: album.id) == nil {
            order.append(album.id)
        }
        commit(next, order: order)
        #if DEBUG
        if !launchLogged, !list.isEmpty {
            launchLogged = true
            TouchLog.log("state launch albums=\(albums.count) songs=\(songs.count) favorites=\(favorites.count) playlists=\(playlistIDs.count) queue=\(queue.count)")
        }
        #endif
    }

    private func commit(_ next: [String: LocalAlbum], order: [String]) {
        var owner: [String: String] = [:]
        var nextSongs: [String: MediaItem] = [:]
        for album in next.values {
            for track in album.tracks {
                owner[track.id] = album.id
                nextSongs[track.id] = track
            }
        }
        var nextKept = kept
        for (id, item) in songs where nextSongs[id] == nil { nextKept[id] = item }
        for id in nextSongs.keys { nextKept[id] = nil }
        var nextRenamed = renamed
        for (oldID, old) in albums where next[oldID] == nil {
            if let target = old.tracks.lazy.compactMap({ owner[$0.id] }).first {
                nextRenamed[oldID] = target
            }
        }
        for id in next.keys { nextRenamed[id] = nil }
        var nextVersions = versions
        for (id, album) in next where albums[id] != album {
            nextVersions[id, default: 0] += 1
        }
        for id in albums.keys where next[id] == nil { nextVersions[id] = nil }

        albumOfSong = owner
        if songs != nextSongs { songs = nextSongs }
        if kept != nextKept { kept = nextKept }
        if albums != next { albums = next }
        if versions != nextVersions { versions = nextVersions }
        if renamed != nextRenamed { renamed = nextRenamed }
        if albumIDs != order {
            albumIDs = order
            listVersion += 1
        }
    }
}
