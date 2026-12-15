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
        case working(done: Int, total: Int, waitingFor: String?, until: Date?)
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
    private var running: Task<Void, Never>?
    private var modules: [String: ModuleInfo] = [:]
    private var turn = ImportModuleTurn(order: [])
    private var paces: [String: ImportPace] = [:]
    private var waking: CheckedContinuation<Void, Never>?
    private var timer: Task<Void, Never>?
    private var waitNumber = 0
    private var inFront = true
    private static let searchLimit = 10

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
        let sources = ModuleRegistry.shared.searchSources
        guard !sources.isEmpty else {
            phase = .stopped(left: total - done, reason: ImportModuleTurn.noModules)
            return
        }
        modules = Dictionary(sources.map { ($0.moduleID, $0) }, uniquingKeysWith: { first, _ in first })
        turn = ImportModuleTurn(order: sources.map(\.moduleID))
        paces = [:]
        phase = .working(done: done, total: total, waitingFor: nil, until: nil)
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

    private func show(waitingFor name: String? = nil, until: Date? = nil) {
        guard isWorking else { return }
        phase = .working(done: done, total: total, waitingFor: name, until: until)
    }

    private enum Asked<Answer> {
        case answered(Answer)
        case gaveUp
        case cancelled
    }

    private func ask<Answer>(_ moduleID: String, _ request: @MainActor () async throws -> Answer) async -> Asked<Answer> {
        while !Task.isCancelled {
            var pace = paces[moduleID] ?? ImportPace(now: Date())
            if pace.givenUp { return .gaveUp }
            let now = Date()
            let wait = pace.take(now: now)
            paces[moduleID] = pace
            if wait > 0 {
                show(waitingFor: modules[moduleID]?.name, until: pace.isHeld(now: now) ? now.addingTimeInterval(wait) : nil)
                await sleep(wait)
                continue
            }
            do {
                let answer = try await request()
                paces[moduleID]?.answered()
                show()
                return .answered(answer)
            } catch {
                if Task.isCancelled { return .cancelled }
                if !inFront {
                    show()
                    await sleep(nil)
                    continue
                }
                let retryAfter = ImportPace.retryAfter(inMessage: error.localizedDescription)
                paces[moduleID]?.refused(retryAfter: retryAfter, now: Date())
            }
        }
        return .cancelled
    }

    private func work() async {
        while var list = pending.first {
            let opened = target.open()
            if opened.created {
                state.apply(.playlistCreated(id: opened.id, name: list.name))
                summary.lists += 1
            }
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
                show()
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

    private func stopForModules() {
        saveFound()
        running = nil
        phase = .stopped(left: total - done, reason: ImportModuleTurn.stopped(names: turn.order.compactMap { modules[$0]?.name }))
    }

    private func item(for song: ImportedSong) async -> MediaItem?? {
        let key = CatalogMerge.matchKey(title: song.title, artist: song.artist)
        let state = LibraryState.shared
        let phone = state.albumIDs.lazy.compactMap { state.albums[$0] }.flatMap(\.tracks)
        if let local = phone.first(where: { CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key }) {
            return .some(local)
        }
        let query = "\(CatalogMerge.leadingArtist(song.artist)) \(song.title)"
        turn.newSong()
        while let moduleID = turn.next, let module = modules[moduleID] {
            switch await ask(moduleID, { try await ModuleRegistry.shared.search(query: query, module: module, limit: Self.searchLimit) }) {
            case .cancelled:
                return nil
            case .gaveUp:
                turn.giveUp(on: moduleID)
            case .answered(let items):
                if let pick = ImportMatch.best(song, among: items.map { (title: $0.title, artist: $0.artistName) }) {
                    return .some(items[pick])
                }
                turn.noMatch(in: moduleID)
            }
        }
        guard turn.anyLeft else {
            stopForModules()
            return nil
        }
        return .some(nil)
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
