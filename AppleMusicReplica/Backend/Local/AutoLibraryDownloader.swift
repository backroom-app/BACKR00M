import Combine
import Foundation
import UIKit

@MainActor
final class AutoLibraryDownloader {
    static let shared = AutoLibraryDownloader()

    private var task: Task<Void, Never>?
    private var runID = 0
    private var pendingKick: Task<Void, Never>?
    private var bag = Set<AnyCancellable>()
    private var started = false
    private var skipUntilRetry = Set<String>()

    private static let minFreeBytes: Int64 = 2_000_000_000

    private init() {}

    func start() {
        guard !started else { return }
        started = true
        ModSettings.shared.$autoDownloadLibrary
            .dropFirst()
            // @Published emits in willSet: hop a runloop so the setting already
            // reads its new value (and any off-main post lands on main).
            .receive(on: DispatchQueue.main)
            .sink { [weak self] on in
                guard let self else { return }
                if on { self.retryAll() } else { self.stop() }
            }
            .store(in: &bag)
        PlaylistStore.shared.$playlists
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.kick() }
            .store(in: &bag)
        LibraryState.shared.watch(.refreshed) { [weak self] in
            guard let self else { return false }
            self.kick()
            return true
        }
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in self?.retryAll() }
            .store(in: &bag)
        kick()
    }

    private func retryAll() {
        skipUntilRetry.removeAll()
        kick()
    }

    private func stop() {
        pendingKick?.cancel()
        task?.cancel()
        task = nil
        runID += 1
        OfflineDownloadManager.discardAutomaticBatches()
    }


    private static let optOutKey = "amr.autoDownloadOptOut.v1"
    private static let batchSize = 25

    private static var optedOut: Set<String> {
        get { Set(FileDefaults.shared.stringArray(forKey: optOutKey) ?? []) }
        set { FileDefaults.shared.set(newValue.sorted(), forKey: optOutKey) }
    }

    static func optOut(ids: [String]) { optedOut.formUnion(ids) }

    static func allowAgain(ids: [String]) {
        guard !optedOut.isDisjoint(with: ids) else { return }
        optedOut.subtract(ids)
    }

    private func kick() {
        guard ModSettings.shared.autoDownloadLibrary else { return }
        pendingKick?.cancel()
        pendingKick = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled, let self, self.task == nil else { return }
            self.runID += 1
            let mine = self.runID
            self.task = Task { [weak self] in
                await self?.run()
                if let self, self.runID == mine { self.task = nil }
            }
        }
    }

    private func run() async {
        await MediaLibrary.shared.ready()
        while ModSettings.shared.autoDownloadLibrary, !Task.isCancelled {
            let pending = pendingItems()
            guard !pending.isEmpty else { return }
            guard Self.hasRoom() else { return }
            NSLog("[AMR][autodl] downloading %d library song(s)", pending.count)
            for offset in stride(from: 0, to: pending.count, by: Self.batchSize) {
                guard Self.hasRoom() else { break }
                let batch = Array(pending[offset..<min(offset + Self.batchSize, pending.count)])
                await OfflineDownloadManager.shared.downloadBatch(
                    batch, label: "Library, \(pending.count - offset) left",
                    refreshAfter: false, keepLatestOnly: false, automatic: true)
                if Task.isCancelled { break }
            }
            await MediaLibrary.shared.refresh(forceScan: true)
            if Task.isCancelled { return }
            for item in pending where !hasLocalCopy(item) { skipUntilRetry.insert(item.id) }
        }
    }

    private static func hasRoom() -> Bool {
        guard let free = try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage else {
            return false
        }
        if free <= minFreeBytes { NSLog("[AMR][autodl] paused: only %lld MB free", free / 1_000_000) }
        return free > minFreeBytes
    }

    private func hasLocalCopy(_ item: MediaItem) -> Bool {
        item.remoteIDs.contains { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }
    }

    private func wantsDownload(_ item: MediaItem, optedOut: Set<String>) -> Bool {
        item.source.isStream
            && !item.isMusicVideo
            && !skipUntilRetry.contains(item.id)
            && !OfflineDownloadManager.isRemovedFromLibrary(item.id)
            && !optedOut.contains(item.id)
            && !OfflineDownloadManager.shared.isDownloading(item.id)
    }

    private func pendingItems() -> [MediaItem] {
        var seen = Set<String>()
        var pending: [MediaItem] = []
        let optedOut = Self.optedOut
        func consider(_ item: MediaItem) {
            guard wantsDownload(item, optedOut: optedOut),
                  seen.insert(item.id).inserted,
                  !hasLocalCopy(item) else { return }
            pending.append(item)
        }
        for album in MediaLibrary.shared.albums { album.tracks.forEach(consider) }
        for playlist in PlaylistStore.shared.playlists { playlist.items.forEach(consider) }
        return pending
    }
}
