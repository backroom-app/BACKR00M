import Foundation
import Observation

enum LibraryChange: Sendable {
    case albums([LocalAlbum])
    case tags([String: DatabaseStore.TagOverride?])
    case downloadTagged(file: URL, tags: DatabaseStore.TagOverride)
    case merge(albumIDs: [String], title: String, artist: String?)
    case unmerge(recordID: String)
    case playlistItemRemoved(itemID: String, playlistID: UUID)
    case playlistRenamed(id: UUID, name: String)
    case playlistReordered(id: UUID, itemIDs: [String])
    case playlistDeleted(id: UUID)
    case playlistCreated(id: UUID, name: String)
    case playlistItemsAdded([MediaItem], playlistID: UUID)
    case playlistItemsMoved(itemIDs: [String], from: UUID, to: UUID)
    case catalogCover(file: URL, where: @MainActor @Sendable (MediaItem) -> Bool)
    case cover(albumID: String, URL?)
    case favorite(MediaItem, Bool)
    case favoriteToggled(MediaItem)
    case streamDownloaded(streamIDs: [String], as: MediaItem)
    case mirrored(LibraryMirror)
    case remember([MediaItem])
    case addedToLibrary([MediaItem])
    case downloads([String: DownloadJobSnapshot])
    case downloadLine(String?)
    case albumDeleted(songIDs: Set<String>)
    case forgetSongs(Set<String>)
    case queue([MediaItem], position: Int)
    case refreshed
    case downloadBatchFinished
    case albumIndexChanged
    case archiveRestored([URL])
    case archiveDeleted([URL])
    case archiveEmptied
}

struct LibraryMirror: Sendable {
    fileprivate enum Shown: Sendable {
        case favorites(Set<String>, kept: [MediaItem])
        case playlists([UserPlaylist])
    }

    fileprivate let shown: Shown

    fileprivate init(_ shown: Shown) { self.shown = shown }
}

extension LibraryMirrors {
    static func watch(_ store: FavoritesStore) {
        hold(LibraryShelf.watch(store.songIDShelf, and: store.storedItemShelf) { ids, items in
            MainActor.assumeIsolated { LibraryState.shared.apply(.mirrored(LibraryMirror(.favorites(ids, kept: items)))) }
        })
    }

    static func watch(_ store: PlaylistStore) {
        hold([store.shelf.watch { playlists in
            MainActor.assumeIsolated { LibraryState.shared.apply(.mirrored(LibraryMirror(.playlists(playlists)))) }
        }])
    }
}

struct LibraryEditOffer: Equatable {
    let id = UUID()
    let kind: LibraryEditUndo.Kind
    fileprivate let revert: [String: DatabaseStore.TagOverride?]
    fileprivate let mergesBefore: Set<String>?
}

struct LibraryWrite: ~Copyable, Sendable {
    private let sealed: Bool

    fileprivate init() { sealed = true }
}

struct LibraryWriter: Sendable {
    let tags: @Sendable ([String: DatabaseStore.TagOverride?]) -> Void
    let downloadTags: @Sendable (URL, DatabaseStore.TagOverride) -> Void
    let merge: @Sendable ([LocalAlbum], String, String?) -> Void
    let favorite: @MainActor @Sendable (MediaItem, Bool) -> Void
    let remember: @MainActor @Sendable ([MediaItem]) -> Void
    let moveFavorites: @MainActor @Sendable ([String], MediaItem) -> Void
    let unmerge: @Sendable (String) -> Void
    let removePlaylistItem: @MainActor @Sendable (String, UUID) -> Void
    let playlistArtwork: @MainActor @Sendable (URL, @MainActor @Sendable (MediaItem) -> Bool) -> Void
    let renamePlaylist: @MainActor @Sendable (UUID, String) -> Void
    let deletePlaylist: @MainActor @Sendable (UUID) -> Void
    let reorderPlaylist: @MainActor @Sendable (UUID, [String]) -> Void
    let createPlaylist: @MainActor @Sendable (UUID, String) -> Void
    let addToPlaylist: @MainActor @Sendable ([MediaItem], UUID) -> Void
    let moveBetweenPlaylists: @MainActor @Sendable ([String], UUID, UUID) -> Void
    let playlistHistory: @MainActor @Sendable (PlaylistHistoryChange) async -> Bool
    let restoreRows: @Sendable ([MediaItem]) -> Void
    let deleteRows: @Sendable (Set<String>) -> Void
    let missingSongs: @Sendable () -> [MediaItem]
    let override: @Sendable (MediaItem) -> DatabaseStore.TagOverride?
    let reload: @MainActor @Sendable () async -> Void
    let files: LibraryFiles

    init(tags: @escaping @Sendable ([String: DatabaseStore.TagOverride?]) -> Void,
         downloadTags: @escaping @Sendable (URL, DatabaseStore.TagOverride) -> Void,
         merge: @escaping @Sendable ([LocalAlbum], String, String?) -> Void,
         favorite: @escaping @MainActor @Sendable (MediaItem, Bool) -> Void,
         remember: @escaping @MainActor @Sendable ([MediaItem]) -> Void,
         unmerge: @escaping @Sendable (String) -> Void,
         removePlaylistItem: @escaping @MainActor @Sendable (String, UUID) -> Void,
         playlistArtwork: @escaping @MainActor @Sendable (URL, @MainActor @Sendable (MediaItem) -> Bool) -> Void,
         renamePlaylist: @escaping @MainActor @Sendable (UUID, String) -> Void,
         deletePlaylist: @escaping @MainActor @Sendable (UUID) -> Void,
         reorderPlaylist: @escaping @MainActor @Sendable (UUID, [String]) -> Void,
         createPlaylist: @escaping @MainActor @Sendable (UUID, String) -> Void,
         addToPlaylist: @escaping @MainActor @Sendable ([MediaItem], UUID) -> Void,
         moveBetweenPlaylists: @escaping @MainActor @Sendable ([String], UUID, UUID) -> Void,
         playlistHistory: @escaping @MainActor @Sendable (PlaylistHistoryChange) async -> Bool,
         restoreRows: @escaping @Sendable ([MediaItem]) -> Void,
         deleteRows: @escaping @Sendable (Set<String>) -> Void,
         missingSongs: @escaping @Sendable () -> [MediaItem],
         override: @escaping @Sendable (MediaItem) -> DatabaseStore.TagOverride?,
         reload: @escaping @MainActor @Sendable () async -> Void,
         moveFavorites: @escaping @MainActor @Sendable ([String], MediaItem) -> Void,
         files: LibraryFiles) {
        self.tags = tags
        self.downloadTags = downloadTags
        self.merge = merge
        self.favorite = favorite
        self.remember = remember
        self.moveFavorites = moveFavorites
        self.unmerge = unmerge
        self.removePlaylistItem = removePlaylistItem
        self.playlistArtwork = playlistArtwork
        self.renamePlaylist = renamePlaylist
        self.deletePlaylist = deletePlaylist
        self.reorderPlaylist = reorderPlaylist
        self.createPlaylist = createPlaylist
        self.addToPlaylist = addToPlaylist
        self.moveBetweenPlaylists = moveBetweenPlaylists
        self.playlistHistory = playlistHistory
        self.restoreRows = restoreRows
        self.deleteRows = deleteRows
        self.missingSongs = missingSongs
        self.override = override
        self.reload = reload
        self.files = files
    }

    static func settled() async { await Work.io.flush() }

    fileprivate static let disk = LibraryWriter(
        tags: { keyed in
            DatabaseStore.writeTagOverridesFile(keyed)
            Work.io.write { DatabaseStore.applyOverridesToEntriesAndPersist() }
        },
        downloadTags: { file, override in
            DatabaseStore.writeTagOverridesFile([DatabaseStore.canonicalOverrideKey(file.path): override])
        },
        merge: { albums, title, artist in
            Work.io.write { DatabaseStore.mergeAlbums(albums, intoTitle: title, albumArtist: artist) }
        },
        favorite: { item, on in FavoritesStore.shared.set(LibraryWrite(), item, favorite: on) },
        remember: { items in FavoritesStore.shared.remember(LibraryWrite(), items) },
        unmerge: { recordID in
            Work.io.write { DatabaseStore.unmergeAlbums(recordID: recordID) }
        },
        removePlaylistItem: { itemID, playlistID in
            PlaylistStore.shared.remove(LibraryWrite(), itemID: itemID, from: playlistID)
        },
        playlistArtwork: { file, match in
            PlaylistStore.shared.replaceArtwork(LibraryWrite(), file: file, where: match)
        },
        renamePlaylist: { id, name in
            PlaylistStore.shared.rename(LibraryWrite(), id: id, name: name)
        },
        deletePlaylist: { id in
            PlaylistStore.shared.delete(LibraryWrite(), id: id)
        },
        reorderPlaylist: { id, itemIDs in
            PlaylistStore.shared.reorder(LibraryWrite(), id: id, orderedItemIDs: itemIDs)
        },
        createPlaylist: { id, name in
            PlaylistStore.shared.create(LibraryWrite(), id: id, name: name)
        },
        addToPlaylist: { items, id in
            PlaylistStore.shared.add(LibraryWrite(), items, to: id)
        },
        moveBetweenPlaylists: { itemIDs, source, target in
            PlaylistStore.shared.move(LibraryWrite(), itemIDs: itemIDs, from: source, to: target)
        },
        playlistHistory: { change in
            await PlaylistStore.shared.applyHistory(LibraryWrite(), change.targets, kind: change.kind, undoes: change.undoes,
                                                    restoredFrom: change.restoredFrom, label: change.label)
        },
        restoreRows: { rows in
            if !rows.isEmpty { DatabaseStore.addToLibrary(rows) }
        },
        deleteRows: { ids in DatabaseStore.deleteFromDatabase(itemIDs: ids) },
        missingSongs: { DatabaseStore.missingTracks() },
        override: { DatabaseStore.tagOverride(for: $0) },
        reload: {
            await LibraryWriter.settled()
            await MediaLibrary.shared.refreshAfterTagEdit()
        },
        moveFavorites: { ids, copy in
            FavoritesStore.shared.moveDownloaded(LibraryWrite(), streamIDs: ids, to: copy)
        },
        files: .disk)
}

extension PlaylistStore {
    static let shared = PlaylistStore(LibraryWrite())
}

extension FavoritesStore {
    static let shared = FavoritesStore(LibraryWrite())
}

extension LibraryWriter: CustomReflectable {
    var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

extension LibraryState: CustomReflectable {
    nonisolated var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

@MainActor
@Observable
fileprivate final class LibraryFields {
    var albumIDs: [String] = []
    var albums: [String: LocalAlbum] = [:]
    var songs: [String: MediaItem] = [:]
    var kept: [String: MediaItem] = [:]
    var versions: [String: Int] = [:]
    var listVersion: Int = 0
    var contentVersion: Int = 0
    var renamed: [String: String] = [:]
    var favorites: Set<String> = []
    var favoriteOrder: [String] = []
    var playlistIDs: [String] = []
    var playlistNames: [String: String] = [:]
    var playlists: [String: [String]] = [:]
    var downloads: [String: DownloadJobSnapshot] = [:]
    var downloadLine: String?
    var queue: [String] = []
    var mergeRecords: [DatabaseStore.MergeRecord]?
    var editUndo: LibraryEditOffer?
    var queuePosition: Int = 0
    var refreshes: Int = 0
    var downloadBatches: Int = 0
    var albumIndexes: Int = 0
    var missingSongs: [MediaItem] = []
}

extension LibraryFields: CustomReflectable {
    nonisolated var customMirror: Mirror { Mirror(self, children: KeyValuePairs<String, Any>()) }
}

extension LibraryChange {
    var name: String {
        if case .mirrored(let feed) = self {
            switch feed.shown {
            case .favorites: return "favorites"
            case .playlists: return "playlists"
            }
        }
        return Mirror(reflecting: self).children.first?.label ?? "\(self)"
    }
}

@MainActor
@Observable
final class LibraryState {
    static let shared = LibraryState(writer: .disk)

    var albumIDs: [String] { fields.albumIDs }
    var albums: [String: LocalAlbum] { fields.albums }
    var songs: [String: MediaItem] { fields.songs }
    var kept: [String: MediaItem] { fields.kept }
    var versions: [String: Int] { fields.versions }
    var listVersion: Int { fields.listVersion }
    var contentVersion: Int { fields.contentVersion }
    var renamed: [String: String] { fields.renamed }
    var favorites: Set<String> { fields.favorites }
    var favoriteOrder: [String] { fields.favoriteOrder }
    var playlistIDs: [String] { fields.playlistIDs }
    var playlistNames: [String: String] { fields.playlistNames }
    var playlists: [String: [String]] { fields.playlists }
    var downloads: [String: DownloadJobSnapshot] { fields.downloads }
    var downloadLine: String? { fields.downloadLine }
    var queue: [String] { fields.queue }
    var queuePosition: Int { fields.queuePosition }
    var refreshes: Int { fields.refreshes }
    var downloadBatches: Int { fields.downloadBatches }
    var albumIndexes: Int { fields.albumIndexes }
    var missingSongs: [MediaItem] { fields.missingSongs }
    var mergeRecords: [DatabaseStore.MergeRecord] { fields.mergeRecords ?? DatabaseStore.loadMergeRecords() }
    var editUndo: LibraryEditOffer? { fields.editUndo }

    @ObservationIgnored private let fields = LibraryFields()
    @ObservationIgnored private var albumOfSong: [String: String] = [:]
    @ObservationIgnored private var libraryIDByKey: [String: String] = [:]
    @ObservationIgnored private var songPlace: [String: Int] = [:]
    @ObservationIgnored private let writer: LibraryWriter
    @ObservationIgnored private var missingCheck = 0
    @ObservationIgnored private var undoing = false
    @ObservationIgnored private let recordingsMemo = VersionedMemo<SameRecordings>()
    @ObservationIgnored private var lastRecordings = SameRecordings.none
    #if DEBUG
    @ObservationIgnored private var launchLogged = false
    #endif

    init(writer: LibraryWriter) {
        self.writer = writer
    }

    func resolve(_ albumID: String) -> String {
        AlbumLookup.resolve(albumID, isPresent: { albums[$0] != nil }, renamed: renamed)
    }

    func album(_ id: String) -> LocalAlbum? {
        albums[resolve(id)]
    }

    func song(_ id: String) -> MediaItem? {
        songs[id] ?? kept[id]
    }

    func override(for item: MediaItem) -> DatabaseStore.TagOverride? {
        writer.override(item)
    }

    func version(of albumID: String) -> Int {
        versions[resolve(albumID)] ?? 0
    }

    func holdingAlbum(ofSong songID: String) -> LocalAlbum? {
        albumOfSong[songID].flatMap { albums[$0] }
    }

    func holds(key: String) -> Bool {
        libraryIDByKey[key] != nil
    }

    func isFavorite(_ songID: String) -> Bool {
        favorites.contains(FavoritesStore.stableKey(songID))
    }

    var favoriteSongs: [MediaItem] {
        var listed = Set<String>()
        var result: [MediaItem] = []
        for id in favoriteOrder where isFavorite(id) {
            let key = FavoritesStore.stableKey(id)
            guard !listed.contains(key),
                  let item = libraryIDByKey[key].flatMap({ songs[$0] }) ?? song(id) else { continue }
            listed.insert(key)
            result.append(item)
        }
        let leftover = favorites.subtracting(listed).compactMap { libraryIDByKey[$0] }
        return result + leftover.sorted { songPlace[$0] ?? .max < songPlace[$1] ?? .max }.compactMap { songs[$0] }
    }

    func playlistSongs(_ id: String) -> [MediaItem] {
        (playlists[id] ?? []).compactMap(song)
    }

    var nowPlaying: MediaItem? {
        queue.indices.contains(queuePosition) ? song(queue[queuePosition]) : nil
    }

    func applyHistory(_ change: PlaylistHistoryChange) async -> Bool {
        await writer.playlistHistory(change)
    }

    func apply(_ change: LibraryChange, reported: Bool = true) {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            let ms = Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
            if ms >= 2 {
                TouchLog.log("state apply \(change.name) \(ms)ms")
            }
        }
        #endif
        if reported { report(change) }
        switch change {
        case .albums(let next):
            replaceAll(with: next)
        case .tags(let edits):
            let offer = undoing ? nil : tagsOffer(edits)
            if applyTags(edits) { reloadAfterEdit() }
            if let offer { fields.editUndo = offer }
        case .downloadTagged(let file, let override):
            writer.downloadTags(file, override)
        case .merge(let ids, let title, let artist):
            let before = Set(mergeRecords.map(\.id))
            let count = Set(ids.compactMap { album($0)?.id }).count
            guard applyMerge(ids, title: title, artist: artist) else { break }
            reloadAfterEdit()
            let merged = DatabaseStore.mergeFields(title: title, artist: artist)?.albumTitle ?? title
            if !undoing { fields.editUndo = LibraryEditOffer(kind: .merge(albums: count, title: merged), revert: [:], mergesBefore: before) }
        case .unmerge(let recordID):
            applyUnmerge(recordID)
            reloadAfterEdit()
        case .playlistItemRemoved(let itemID, let playlistID):
            writer.removePlaylistItem(itemID, playlistID)
        case .catalogCover(let file, let match):
            showCatalogCover(file, match)
        case .playlistRenamed(let id, let name):
            writer.renamePlaylist(id, name)
        case .playlistReordered(let id, let itemIDs):
            writer.reorderPlaylist(id, itemIDs)
        case .playlistCreated(let id, let name):
            writer.createPlaylist(id, name)
        case .playlistItemsAdded(let items, let id):
            writer.addToPlaylist(items, id)
        case .playlistItemsMoved(let itemIDs, let source, let target):
            writer.moveBetweenPlaylists(itemIDs, source, target)
        case .playlistDeleted(let id):
            writer.deletePlaylist(id)
        case .cover(let id, let url):
            applyCover(resolve(id), url)
            if let offer = fields.editUndo, let album = album(id),
               LibraryEditUndo.isCover(offer.kind, songs: Set(offer.revert.keys), album: Set(album.tracks.map(\.id))) {
                fields.editUndo = LibraryEditOffer(kind: .cover, revert: offer.revert, mergesBefore: nil)
            }
        case .favorite(let item, let on):
            setFavorite(item, on)
        case .favoriteToggled(let item):
            setFavorite(item, !isFavorite(item.id))
        case .streamDownloaded(let ids, let copy):
            moveFavorites(ids, to: copy)
        case .mirrored(let feed):
            show(feed.shown)
        case .remember(let items):
            writer.remember(items)
        case .addedToLibrary(let items):
            guard !items.isEmpty else { return }
            AlbumDownloads.addedToLibrary(ids: Set(items.map(\.id)))
            writer.restoreRows(items)
        case .downloads(let all):
            if downloads != all { fields.downloads = all }
        case .downloadLine(let line):
            if downloadLine != line { fields.downloadLine = line }
        case .albumDeleted(let ids):
            AlbumDownloads.removedFromLibrary(ids: ids)
            writer.deleteRows(ids)
            dropMissing(ids)
            rescanLater()
        case .forgetSongs(let ids):
            guard !ids.isEmpty else { break }
            AlbumDownloads.removedFromLibrary(ids: ids)
            writer.deleteRows(ids)
            dropMissing(ids)
        case .queue(let items, let position):
            keep(items)
            let ids = items.map(\.id)
            if queue != ids { fields.queue = ids }
            if queuePosition != position { fields.queuePosition = position }
        case .refreshed:
            fields.refreshes += 1
        case .downloadBatchFinished:
            fields.downloadBatches += 1
        case .albumIndexChanged:
            fields.albumIndexes += 1
        case .archiveRestored(let files):
            guard !files.isEmpty else { return }
            writer.files.restoreArchived(files)
            rescanLater()
        case .archiveDeleted(let files):
            guard !files.isEmpty else { return }
            writer.files.deleteArchived(files)
        case .archiveEmptied:
            writer.files.emptyArchive()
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
        case .catalogCover(let file, _):
            note("Playlist artwork", .url(file), nil)
        case .cover(let id, _):
            note("New cover for", .text(album(id)?.title ?? "an album"), nil)
        case .favorite(let item, let on):
            note(on ? "Favorite" : "Unfavorite", .text(item.title), nil)
        case .queue(let items, _):
            guard queue.count != items.count || queue != items.map(\.id) else { return }
            note("Queue", .text("\(items.count) songs"), nil)
        case .downloadBatchFinished:
            note("Download batch finished", .text(""), nil)
        case .albumIndexChanged:
            note("Album index changed", .text(""), nil)
        case .downloadTagged, .albumDeleted, .forgetSongs, .favoriteToggled, .mirrored, .remember, .addedToLibrary, .downloads, .downloadLine, .refreshed, .playlistItemsMoved, .playlistItemsAdded, .playlistRenamed, .playlistDeleted, .playlistReordered, .playlistCreated, .streamDownloaded,
             .archiveRestored, .archiveDeleted, .archiveEmptied:
            break
        }
    }

    enum Signal: Sendable { case refreshed, albumIndexChanged, album(String) }

    func watch(_ signal: Signal, _ action: @escaping @MainActor () -> Bool) {
        withObservationTracking {
            switch signal {
            case .refreshed: _ = refreshes
            case .albumIndexChanged: _ = albumIndexes
            case .album(let id): _ = version(of: id)
            }
        } onChange: {
            Work.onMain {
                let keepWatching = action()
                #if DEBUG
                TouchLog.log("state watch \(keepWatching ? "fired" : "stopped") \(signal)")
                #endif
                if keepWatching { self.watch(signal, action) }
            }
        }
    }

    private func show(_ shown: LibraryMirror.Shown) {
        switch shown {
        case .favorites(let keys, let items):
            keep(items)
            if favorites != keys { fields.favorites = keys }
            let order = items.map(\.id)
            if favoriteOrder != order { fields.favoriteOrder = order }
        case .playlists(let all):
            for playlist in all { store(playlist) }
            let ids = all.map(\.id.uuidString)
            for id in playlistIDs where !ids.contains(id) {
                fields.playlists[id] = nil
                fields.playlistNames[id] = nil
            }
            if playlistIDs != ids { fields.playlistIDs = ids }
        }
    }

    private func setFavorite(_ item: MediaItem, _ on: Bool) {
        keep([item])
        let key = FavoritesStore.stableKey(item.id)
        fields.favoriteOrder.removeAll { FavoritesStore.stableKey($0) == key }
        if on {
            fields.favorites.insert(key)
            fields.favoriteOrder.insert(item.id, at: 0)
        } else {
            fields.favorites.remove(key)
        }
        writer.favorite(item, on)
    }

    private func moveFavorites(_ ids: [String], to copy: MediaItem) {
        let now = FavoriteMove.Favorites(keys: favorites, order: favoriteOrder)
        let next = FavoriteMove.downloaded(now, streamIDs: ids, as: copy.id)
        guard next != now else { return }
        keep([copy])
        fields.favorites = next.keys
        fields.favoriteOrder = next.order
        writer.moveFavorites(ids, copy)
    }

    private func dropMissing(_ ids: Set<String>) {
        let left = missingSongs.filter { !ids.contains($0.id) }
        if left != missingSongs { fields.missingSongs = left }
    }

    private func findMissing() {
        missingCheck += 1
        let check = missingCheck
        let find = writer.missingSongs
        Task { @MainActor in
            let missing = await Work.background { find() }
            guard check == self.missingCheck, self.missingSongs != missing else { return }
            self.fields.missingSongs = missing
        }
    }

    private func keep(_ items: [MediaItem]) {
        for item in items where songs[item.id] == nil {
            let shown = writer.override(item).map {
                DatabaseStore.applyingFields($0, to: DatabaseStore.applyingCustomArtwork($0, to: item))
            } ?? item
            if kept[item.id] != shown { fields.kept[item.id] = shown }
        }
    }

    private func store(_ playlist: UserPlaylist) {
        let id = playlist.id.uuidString
        keep(playlist.items)
        let ids = playlist.items.map(\.id)
        if playlists[id] != ids { fields.playlists[id] = ids }
        if playlistNames[id] != playlist.name { fields.playlistNames[id] = playlist.name }
        if !playlistIDs.contains(id) { fields.playlistIDs.append(id) }
    }

    func undoEdit(_ id: UUID) async -> Bool {
        guard let offer = fields.editUndo, offer.id == id else { return false }
        fields.editUndo = nil
        undoing = true
        if !offer.revert.isEmpty { apply(.tags(offer.revert), reported: false) }
        undoing = false
        guard let before = offer.mergesBefore else { return true }
        await LibraryWriter.settled()
        let made = DatabaseStore.loadMergeRecords().filter { !before.contains($0.id) }
        undoing = true
        for record in made { apply(.unmerge(recordID: record.id), reported: false) }
        undoing = false
        return !made.isEmpty
    }

    private func tagsOffer(_ edits: [String: DatabaseStore.TagOverride?]) -> LibraryEditOffer? {
        let revert = LibraryEditUndo.reverting(edits) { id in song(id).map { writer.override($0) } }
        guard let kind = LibraryEditUndo.kind(of: edits, reverting: revert) else { return nil }
        return LibraryEditOffer(kind: kind, revert: revert, mergesBefore: nil)
    }

    private func applyTags(_ edits: [String: DatabaseStore.TagOverride?]) -> Bool {
        guard !edits.isEmpty else { return false }
        var keyed: [String: DatabaseStore.TagOverride?] = [:]
        for (id, override) in edits {
            keyed[song(id).map(DatabaseStore.overrideKey(for:)) ?? SongKey.overrideKey(songID: id)] = .some(override)
        }
        writer.tags(keyed)
        retag(edits)
        return true
    }

    private func applyMerge(_ ids: [String], title: String, artist: String?) -> Bool {
        let sources = ids.compactMap(album)
        guard !sources.isEmpty, let merged = DatabaseStore.mergeFields(title: title, artist: artist) else { return false }
        writer.merge(sources, title, artist)
        var edits: [String: DatabaseStore.TagOverride?] = [:]
        for track in sources.flatMap(\.tracks) {
            var override = writer.override(track) ?? DatabaseStore.TagOverride()
            override.albumTitle = merged.albumTitle
            if let artist = merged.albumArtistName { override.albumArtistName = artist }
            edits[track.id] = .some(override)
        }
        retag(edits)
        return true
    }

    private func applyUnmerge(_ recordID: String) {
        let byKey = DatabaseStore.unmergeEdits(recordID: recordID)
        let left = mergeRecords.filter { $0.id != recordID }
        writer.unmerge(recordID)
        if fields.mergeRecords != left { fields.mergeRecords = left }
        guard !byKey.isEmpty else { return }
        var edits: [String: DatabaseStore.TagOverride?] = [:]
        for (id, item) in kept.merging(songs, uniquingKeysWith: { _, inLibrary in inLibrary }) {
            if let override = byKey[DatabaseStore.overrideKey(for: item)] { edits[id] = .some(override) }
        }
        retag(edits)
    }

    private func reloadAfterEdit() {
        let writer = self.writer
        Task { @MainActor in
            await writer.reload()
            let records = DatabaseStore.loadMergeRecords()
            if self.fields.mergeRecords != records { self.fields.mergeRecords = records }
        }
    }

    private func rescanLater() {
        let files = writer.files
        Task { @MainActor in await files.rescan() }
    }

    private func applyCover(_ id: String, _ url: URL?) {
        guard let album = albums[id] else { return }
        let tracks = album.tracks.map { track -> MediaItem in
            var track = current(track)
            track.artworkURL = url
            return track
        }
        var next = albums
        next[id] = album.replacing(tracks: tracks).replacing(artworkURL: url)
        commit(next, order: albumIDs)
    }

    private func showCatalogCover(_ file: URL, _ match: @escaping @MainActor @Sendable (MediaItem) -> Bool) {
        writer.files.catalogCover(file, match)
        writer.playlistArtwork(file, match)
        var touched: Set<String> = []
        for (id, song) in songs where song.artworkURL != file && match(song) {
            fields.songs[id] = song.withArtwork(file)
            if let owner = albumOfSong[id] { touched.insert(owner) }
        }
        for (id, song) in kept where song.artworkURL != file && match(song) {
            fields.kept[id] = song.withArtwork(file)
        }
        if !touched.isEmpty { regroup(touched) }
    }

    private func retag(_ edits: [String: DatabaseStore.TagOverride?]) {
        var touched: Set<String> = []
        for (songID, override) in edits {
            guard let old = songs[songID] ?? kept[songID] else { continue }
            let base = DatabaseStore.fileTags(of: old).map { $0.restored(onto: old) } ?? old
            let new = override.map { DatabaseStore.applyingFields($0, to: DatabaseStore.applyingCustomArtwork($0, to: base)) } ?? base
            guard new != old else { continue }
            guard songs[songID] != nil else {
                fields.kept[songID] = new
                continue
            }
            fields.songs[songID] = new
            if let owner = albumOfSong[songID] { touched.insert(owner) }
        }
        if !touched.isEmpty { regroup(touched) }
    }

    private func currentTracks(of ids: Set<String>) -> [MediaItem] {
        ids.flatMap { id in albums[id]?.tracks.map(current) ?? [] }
    }

    private func current(_ track: MediaItem) -> MediaItem {
        songs[track.id] ?? track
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
                next[id].map { AlbumOrder.titleBefore(album.title, $0.title) } ?? false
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
        findMissing()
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
        var gone: [String: [String]] = [:]
        for (oldID, old) in albums where next[oldID] == nil { gone[oldID] = old.tracks.map(\.id) }
        let nextRenamed = AlbumLookup.renames(renamed, gone: gone, owner: owner, present: next.keys)
        var nextVersions = versions
        var changed: [String] = []
        for (id, album) in next where albums[id] != album {
            nextVersions[id, default: 0] += 1
            changed.append(id)
        }
        let removed = albums.keys.filter { next[$0] == nil }
        for id in removed { nextVersions[id] = nil }
        let albumsChanged = !changed.isEmpty || !removed.isEmpty
        let orderChanged = albumIDs != order

        if albumsChanged || orderChanged { fields.contentVersion += 1 }
        albumOfSong = owner
        if nextSongs.count != songs.count || nextSongs.keys.contains(where: { songs[$0] == nil }) {
            libraryIDByKey = Dictionary(nextSongs.keys.map { (FavoritesStore.stableKey($0), $0) },
                                        uniquingKeysWith: { first, second in min(first, second) })
        }
        if orderChanged || !removed.isEmpty
            || changed.contains(where: { albums[$0]?.tracks.map(\.id) != next[$0]?.tracks.map(\.id) }) {
            var place: [String: Int] = [:]
            for track in order.compactMap({ next[$0] }).flatMap(\.tracks) where place[track.id] == nil {
                place[track.id] = place.count
            }
            songPlace = place
        }
        if songs != nextSongs { fields.songs = nextSongs }
        if kept != nextKept { fields.kept = nextKept }
        if albumsChanged { fields.albums = next }
        if versions != nextVersions { fields.versions = nextVersions }
        if renamed != nextRenamed { fields.renamed = nextRenamed }
        if orderChanged {
            fields.albumIDs = order
            fields.listVersion += 1
        }
    }
}

struct LibraryFiles: Sendable {
    let isLoaded: @MainActor @Sendable () -> Bool
    let isScanning: @MainActor @Sendable () -> Bool
    let loaded: @MainActor @Sendable () async -> Void
    let rescan: @MainActor @Sendable () async -> Void
    let sameRecordings: @MainActor @Sendable () -> SameRecordings?
    let soundVerdicts: @MainActor @Sendable () -> Int
    let dropFileRows: @MainActor @Sendable () -> Void
    let duplicatePairs: @MainActor @Sendable () async -> LibraryDuplicatePairs
    let archive: @MainActor @Sendable ([MediaItem]) -> LibraryArchive
    let replaceAudio: @MainActor @Sendable (URL, URL) throws -> Void
    let catalogCover: @MainActor @Sendable (URL, @MainActor @Sendable (MediaItem) -> Bool) -> Void
    let archived: @Sendable () async -> [ArchivedSong]
    let archivedInfo: @Sendable (URL) async -> MediaItem?
    let restoreArchived: @MainActor @Sendable ([URL]) -> Void
    let deleteArchived: @MainActor @Sendable ([URL]) -> Void
    let emptyArchive: @MainActor @Sendable () -> Void
    let removeEmptiedFolder: @MainActor @Sendable (EmptiedFolder) -> Void
    let importItem: @Sendable (URL) async throws -> Int
    let search: @MainActor @Sendable (String) -> [LibraryHit<LocalAlbum>]
    let versions: @MainActor @Sendable (LocalAlbum) -> [LocalAlbum]
    let related: @MainActor @Sendable (LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])
    let checkSounds: @MainActor @Sendable ([MediaItem]) async -> Bool
    let savedID: @MainActor @Sendable (MediaItem) -> String?
}

struct LibraryDuplicatePairs {
    let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
    let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
}

extension LibraryState {
    var isLoaded: Bool {
        _ = fields.albumIndexes
        return writer.files.isLoaded()
    }

    var isScanning: Bool {
        _ = fields.albumIndexes
        return writer.files.isScanning()
    }

    func rescan() async {
        await writer.files.rescan()
    }

    func reloadLibrary() async {
        writer.files.dropFileRows()
        await rescan()
    }

    func songsOnceLoaded() async -> [MediaItem] {
        await writer.files.loaded()
        return albumIDs.compactMap { albums[$0] }.flatMap(\.tracks)
    }

    func sameRecordings() -> [[String]] {
        recordings().groups
    }

    func copies(of songs: [MediaItem]) -> [String: [VersionDuplicates.Copy]] {
        let all = recordings().copies
        var found: [String: [VersionDuplicates.Copy]] = [:]
        for song in songs { found[song.id] = all[song.id] }
        return found
    }

    private func recordings() -> SameRecordings {
        let version = fields.contentVersion
        let key = "\(fields.albumIndexes)|\(writer.files.soundVerdicts())"
        guard !writer.files.isScanning() else { return lastRecordings }
        if let kept = recordingsMemo.peek(version: version, key: key) { return kept }
        guard let found = writer.files.sameRecordings() else { return lastRecordings }
        lastRecordings = found
        return recordingsMemo.value(version: version, key: key) { found }
    }

    func duplicatePairs() async -> LibraryDuplicatePairs {
        await writer.files.duplicatePairs()
    }

    @discardableResult
    func archive(_ songs: [MediaItem]) -> LibraryArchive {
        let archived = writer.files.archive(songs)
        guard !archived.moved.isEmpty else { return archived }
        drop(Set(archived.moved.map(\.id)))
        rescanLater()
        return archived
    }

    func removeEmptiedFolder(_ folder: EmptiedFolder) {
        writer.files.removeEmptiedFolder(folder)
    }

    func archivedFiles() async -> [ArchivedSong] {
        await writer.files.archived()
    }

    @discardableResult
    func importFiles(_ urls: [URL]) async -> LibraryImport {
        var run = LibraryImport(total: urls.count)
        guard !urls.isEmpty else { return run }
        for url in urls {
            do {
                run.imported += try await writer.files.importItem(url)
            } catch {
                run.failed += 1
            }
        }
        await writer.files.rescan()
        return run
    }

    func replaceAudio(of song: MediaItem, with file: URL) throws {
        guard let original = song.localFileURL else { throw CocoaError(.fileNoSuchFile) }
        try writer.files.replaceAudio(original, file)
        rescanLater()
    }

    private func drop(_ ids: Set<String>) {
        var next = albums
        for (id, album) in albums where album.tracks.contains(where: { ids.contains($0.id) }) {
            let left = album.tracks.filter { !ids.contains($0.id) }
            next[id] = left.isEmpty ? nil : album.replacing(tracks: left)
        }
        commit(next, order: albumIDs.filter { next[$0] != nil })
    }
}

extension LibraryState {
    func albumsOnceLoaded() async -> [LocalAlbum] {
        await writer.files.loaded()
        return albumIDs.compactMap { albums[$0] }
    }

    func search(_ text: String) -> [LibraryHit<LocalAlbum>] {
        writer.files.search(text)
    }
}

extension LibraryState {
    func albumVersions(of album: LocalAlbum) -> [LocalAlbum] {
        writer.files.versions(album)
    }

    func relatedAlbums(of album: LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum]) {
        writer.files.related(album)
    }

    func listenForSameRecordings(of songs: [MediaItem]) async {
        guard await writer.files.checkSounds(songs) else { return }
        fields.contentVersion += 1
        apply(.albumIndexChanged, reported: false)
    }

    func libraryAlbum(holding songs: [MediaItem]) -> (inLibrary: Bool, album: LocalAlbum?) {
        guard !songs.isEmpty else { return (false, nil) }
        var ids: Set<String> = []
        for song in songs {
            let saved = writer.files.savedID(song)
            guard holds(key: SongKey.stable(song.id)) || saved != nil else { return (false, nil) }
            ids.insert(song.id)
            if let saved { ids.insert(saved) }
        }
        return (true, albumIDs.lazy.compactMap { self.albums[$0] }.first { $0.tracks.contains { ids.contains($0.id) } })
    }
}

extension LibraryState {
    private static let songLists = VersionedMemo<[String]>()

    func songs(sortedBy sort: LibrarySongSort) -> [MediaItem] {
        Self.songLists.value(version: contentVersion, key: "\(ObjectIdentifier(self).hashValue)|\(sort.rawValue)") {
            let all = LibraryLists.songIDs(albumIDs: albumIDs) { album($0)?.tracks.map(\.id) }.compactMap { song($0) }
            return LibraryLists.ordered(all, sort: sort) { albumIDs.map { album($0)?.tracks.map(\.id) ?? [] } }.map(\.id)
        }
        .compactMap { song($0) }
    }

    func archivedSong(_ file: ArchivedSong) async -> MediaItem? {
        guard var item = await writer.files.archivedInfo(file.url) else { return nil }
        if item.artworkURL.map({ !FileManager.default.fileExists(atPath: $0.path) }) ?? true {
            item.artworkURL = libraryCover(of: item, fileStem: file.url.deletingPathExtension().lastPathComponent)
        }
        return item
    }

    private func libraryCover(of item: MediaItem, fileStem: String) -> URL? {
        let shelf = albumIDs.compactMap { albums[$0] }
        if let key = Covers.albumKey(for: item),
           let art = shelf.first(where: { album in
               album.tracks.contains { Covers.albumKey(for: $0) == key }
           })?.artworkURL {
            return art
        }
        return shelf.first { album in
            album.tracks.contains {
                ArchiveTitle.isSameSong(libraryTitle: $0.title, libraryArtist: $0.artistName, fileStem: fileStem,
                                        savedTitle: item.title, savedArtist: item.artistName)
            }
        }?.artworkURL
    }
}

struct AlbumRemoval: Sendable {
    let files: [MediaItem]
    var archivesFiles: Bool { !files.isEmpty }

    fileprivate init(files: [MediaItem]) {
        self.files = files
    }
}

extension LibraryState {
    nonisolated static func removal(of album: LocalAlbum) -> AlbumRemoval {
        AlbumRemoval(files: album.tracks.filter {
            $0.localFileURL.map { FileManager.default.fileExists(atPath: $0.path) } ?? false
        })
    }
}
