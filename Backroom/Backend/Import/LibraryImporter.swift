import Foundation
import MediaPlayer

@MainActor
final class LibraryImporter: ObservableObject {
    static let shared = LibraryImporter()

    struct Summary: Equatable {
        var lists = 0
        var found = 0
        var total = 0
        var missed: [ImportedSong] = []
    }

    enum Phase: Equatable {
        case idle
        case working(done: Int, total: Int)
        case stopped(left: Int, reason: String)
        case finished(Summary)
    }

    @Published private(set) var phase = Phase.idle

    private let state = LibraryState.shared
    private var pending: [ImportedList] = []
    private var target = ImportPlaylist()
    private var summary = Summary()
    private var total = 0
    private var done = 0
    private var byStoreID: [String: MediaItem] = [:]
    private var running: Task<Void, Never>?
    private static let lookupBatch = 150
    private static let searchLimit = "5"

    var isWorking: Bool {
        if case .working = phase { return true }
        return false
    }

    func start(_ lists: [ImportedList]) {
        guard !isWorking else { return }
        let lists = lists.filter { !$0.songs.isEmpty }
        guard !lists.isEmpty else {
            phase = .stopped(left: 0, reason: "No songs were found in that.")
            return
        }
        pending = lists
        target.reset()
        summary = Summary()
        byStoreID = [:]
        total = lists.reduce(0) { $0 + $1.songs.count }
        done = 0
        run()
    }

    func resume() {
        guard case .stopped(let left, _) = phase, left > 0 else { return }
        run()
    }

    private func run() {
        phase = .working(done: done, total: total)
        running = Task { await work() }
    }

    private func work() async {
        while var list = pending.first {
            let opened = target.open()
            if opened.created {
                state.apply(.playlistCreated(id: opened.id, name: list.name))
                summary.lists += 1
            }
            if let reason = await lookUpStoreIDs(list.songs) {
                stop(reason)
                return
            }
            while let song = list.songs.first {
                let result = await item(for: song)
                switch result {
                case .failure(let reason):
                    stop(reason)
                    return
                case .success(let item):
                    if let item {
                        target.keep(item)
                        summary.found += 1
                    } else {
                        summary.missed.append(song)
                    }
                }
                list.songs.removeFirst()
                pending[0] = list
                done += 1
                phase = .working(done: done, total: total)
            }
            saveFound()
            pending.removeFirst()
            target.close()
        }
        summary.total = total
        phase = .finished(summary)
        running = nil
    }

    private func saveFound() {
        guard let saved = target.save() else { return }
        state.apply(.playlistItemsAdded(saved.items, playlistID: saved.id))
    }

    private func stop(_ reason: String) {
        saveFound()
        phase = .stopped(left: total - done, reason: reason)
        running = nil
    }

    private enum Lookup {
        case success(MediaItem?)
        case failure(String)
    }

    private static let busy = "Apple's catalog stopped answering for now. Tap Continue in a minute to pick up where it left off."

    private func lookUpStoreIDs(_ songs: [ImportedSong]) async -> String? {
        let ids = songs.compactMap(\.storeID).filter { byStoreID["catalog.itunes:\($0)"] == nil }
        var start = 0
        while start < ids.count {
            let batch = ids[start..<min(start + Self.lookupBatch, ids.count)]
            do {
                let rows = try await ITunesProvider.results(.lookup, ["id": batch.joined(separator: ","), "entity": "song"],
                                                            what: "import lookup")
                for item in rows.compactMap({ ITunesProvider.item(from: $0) }) { byStoreID[item.id] = item }
            } catch {
                return Self.busy
            }
            start += Self.lookupBatch
        }
        return nil
    }

    private func item(for song: ImportedSong) async -> Lookup {
        if let storeID = song.storeID, let item = byStoreID["catalog.itunes:\(storeID)"] { return .success(item) }
        let key = CatalogMerge.matchKey(title: song.title, artist: song.artist)
        let state = LibraryState.shared
        let phone = state.albumIDs.lazy.compactMap { state.albums[$0] }.flatMap(\.tracks)
        if let local = phone.first(where: { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }) {
            return .success(local)
        }
        do {
            let rows = try await ITunesProvider.results(.search, ["term": "\(CatalogMerge.leadingArtist(song.artist)) \(song.title)",
                                                                  "media": "music", "entity": "song", "limit": Self.searchLimit],
                                                        what: "import search")
            let items = rows.compactMap { ITunesProvider.item(from: $0) }
            let pick = ImportMatch.best(song, among: items.map { (title: $0.title, artist: $0.artistName) })
            return .success(pick.map { items[$0] })
        } catch {
            return .failure(Self.busy)
        }
    }

    func phoneLists() async -> [ImportedList]? {
        let status = await withCheckedContinuation { done in
            MPMediaLibrary.requestAuthorization { done.resume(returning: $0) }
        }
        guard status == .authorized else { return nil }
        return await Work.background(.userInitiated) {
            func song(_ item: MPMediaItem) -> ImportedSong? {
                guard let title = item.title, let artist = item.artist else { return nil }
                let storeID = item.playbackStoreID
                return ImportedSong(title: title, artist: artist, album: item.albumTitle,
                                    storeID: storeID.isEmpty || storeID == "0" ? nil : storeID)
            }
            var lists: [ImportedList] = []
            for case let playlist as MPMediaPlaylist in MPMediaQuery.playlists().collections ?? [] {
                lists.append(ImportedList(name: playlist.name ?? "Apple Music Playlist", songs: playlist.items.compactMap(song)))
            }
            lists.append(ImportedList(name: "Apple Music Library", songs: (MPMediaQuery.songs().items ?? []).compactMap(song)))
            return LibraryImportFile.clean(lists)
        }
    }
}
