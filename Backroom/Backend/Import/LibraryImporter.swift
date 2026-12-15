import Foundation
import MediaPlayer
import UIKit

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
        case working(done: Int, total: Int, waitingUntil: Date?)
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
    private var pace = ImportPace(now: Date())
    private var waking: CheckedContinuation<Void, Never>?
    private var timer: Task<Void, Never>?
    private var waitNumber = 0
    private var inFront = true
    private static let lookupBatch = 150
    private static let searchLimit = "5"

    private init() {
        let center = NotificationCenter.default
        center.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in LibraryImporter.shared.cameToFront() }
        }
        center.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { _ in
            Task { @MainActor in LibraryImporter.shared.inFront = false }
        }
    }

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

    func cancel() {
        guard isWorking else { return }
        running?.cancel()
        running = nil
        wake()
        saveFound()
        phase = .stopped(left: total - done, reason: "Import cancelled. The songs found so far are in the playlist.")
    }

    private func run() {
        phase = .working(done: done, total: total, waitingUntil: nil)
        running = Task { await work() }
    }

    private func cameToFront() {
        inFront = true
        wake()
    }

    private func wake() {
        timer?.cancel()
        timer = nil
        waitNumber += 1
        waking?.resume()
        waking = nil
    }

    private func sleep(_ seconds: TimeInterval?) async {
        wake()
        let number = waitNumber
        await withCheckedContinuation { continuation in
            waking = continuation
            guard let seconds else { return }
            timer = Task { @MainActor in
                await Work.pause(seconds)
                if waitNumber == number { wake() }
            }
        }
    }

    private func show(waitingUntil: Date?) {
        guard isWorking else { return }
        phase = .working(done: done, total: total, waitingUntil: waitingUntil)
    }

    private func ask<Answer>(_ request: @MainActor () async throws -> Answer) async -> Answer? {
        while !Task.isCancelled {
            let now = Date()
            let wait = pace.take(now: now)
            if wait > 0 {
                show(waitingUntil: pace.isHeld(now: now) ? now.addingTimeInterval(wait) : nil)
                await sleep(wait)
                continue
            }
            do {
                let answer = try await request()
                pace.answered()
                show(waitingUntil: nil)
                return answer
            } catch {
                if Task.isCancelled { return nil }
                if !inFront {
                    show(waitingUntil: nil)
                    await sleep(nil)
                    continue
                }
                var retryAfter: String?
                if case .limited(let header)? = error as? SearchError { retryAfter = header }
                pace.refused(retryAfter: ImportPace.retryAfter(retryAfter, now: Date()), now: Date())
            }
        }
        return nil
    }

    private func work() async {
        while var list = pending.first {
            let opened = target.open()
            if opened.created {
                state.apply(.playlistCreated(id: opened.id, name: list.name))
                summary.lists += 1
            }
            guard await lookUpStoreIDs(list.songs) else { return }
            while let song = list.songs.first {
                guard let found = await item(for: song) else { return }
                if let item = found {
                    target.keep(item)
                    summary.found += 1
                } else {
                    summary.missed.append(song)
                }
                list.songs.removeFirst()
                pending[0] = list
                done += 1
                show(waitingUntil: nil)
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

    private func lookUpStoreIDs(_ songs: [ImportedSong]) async -> Bool {
        let ids = songs.compactMap(\.storeID).filter { byStoreID["catalog.itunes:\($0)"] == nil }
        var start = 0
        while start < ids.count {
            let batch = ids[start..<min(start + Self.lookupBatch, ids.count)]
            guard let rows = await ask({
                try await ITunesProvider.results(.lookup, ["id": batch.joined(separator: ","), "entity": "song"],
                                                 what: "import lookup")
            }) else { return false }
            for item in rows.compactMap({ ITunesProvider.item(from: $0) }) { byStoreID[item.id] = item }
            start += Self.lookupBatch
        }
        return true
    }

    private func item(for song: ImportedSong) async -> MediaItem?? {
        if let storeID = song.storeID, let item = byStoreID["catalog.itunes:\(storeID)"] { return .some(item) }
        let key = CatalogMerge.matchKey(title: song.title, artist: song.artist)
        let state = LibraryState.shared
        let phone = state.albumIDs.lazy.compactMap { state.albums[$0] }.flatMap(\.tracks)
        if let local = phone.first(where: { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }) {
            return .some(local)
        }
        guard let rows = await ask({
            try await ITunesProvider.results(.search, ["term": "\(CatalogMerge.leadingArtist(song.artist)) \(song.title)",
                                                       "media": "music", "entity": "song", "limit": Self.searchLimit],
                                             what: "import search")
        }) else { return nil }
        let items = rows.compactMap { ITunesProvider.item(from: $0) }
        let pick = ImportMatch.best(song, among: items.map { (title: $0.title, artist: $0.artistName) })
        return .some(pick.map { items[$0] })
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
