import Combine
import Foundation
import UIKit

/// "Auto Download Library": downloads every streamed song that is in the
/// library (Albums / Artists / Songs / Recently Added all read the same
/// database) or in any playlist, through the normal offline downloader, and
/// keeps checking as the library and playlists change.
///
/// Reuses `OfflineDownloadManager.downloadBatch`, so downloaded files land in
/// the library exactly like a manual album download. Local-file songs are
/// never touched.
@MainActor
final class AutoLibraryDownloader {
    static let shared = AutoLibraryDownloader()

    private var task: Task<Void, Never>?
    private var pendingKick: Task<Void, Never>?
    private var bag = Set<AnyCancellable>()
    private var started = false
    /// Ids that failed (or never got a local copy) this session: retried only
    /// on the next foreground, so a broken link can't loop forever through the
    /// library-refresh notification each batch ends with.
    private var failed = Set<String>()

    /// Auto Download pauses below this much free space.
    private static let minFreeBytes: Int64 = 2_000_000_000

    private init() {}

    /// Wire the triggers. Call once, after the library is up (MusicBackend.warmUp).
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
                if on { self.failed.removeAll(); self.kick() } else { self.stop() }
            }
            .store(in: &bag)
        PlaylistStore.shared.$playlists
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.kick() }
            .store(in: &bag)
        NotificationCenter.default.publisher(for: .AMRLibraryDidRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.kick() }
            .store(in: &bag)
        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in self?.failed.removeAll(); self?.kick() }
            .store(in: &bag)
        kick()
    }

    /// Turning the toggle off cancels the running batch (downloadBatch checks
    /// cancellation between tracks; files already saved stay).
    private func stop() {
        pendingKick?.cancel()
        task?.cancel()
        task = nil
        OfflineDownloadManager.discardAutomaticBatches()
    }

    // MARK: opt-outs (review PR #7)

    /// Songs whose download the user removed: Auto Download leaves them streaming
    /// (it re-fetched them within seconds). A manual download clears the opt-out.
    private nonisolated static let optOutKey = "amr.autoDownloadOptOut.v1"

    nonisolated static func optOut(ids: [String]) {
        var set = Set(FileDefaults.shared.stringArray(forKey: optOutKey) ?? [])
        set.formUnion(ids)
        FileDefaults.shared.set(Array(set), forKey: optOutKey)
    }

    nonisolated static func allowAgain(ids: [String]) {
        var set = Set(FileDefaults.shared.stringArray(forKey: optOutKey) ?? [])
        guard !set.isDisjoint(with: ids) else { return }
        set.subtract(ids)
        FileDefaults.shared.set(Array(set), forKey: optOutKey)
    }

    /// Debounced: refreshes and playlist edits arrive in bursts.
    private func kick() {
        guard ModSettings.shared.autoDownloadLibrary else { return }
        pendingKick?.cancel()
        pendingKick = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled, let self, self.task == nil else { return }
            self.task = Task { [weak self] in
                await self?.run()
                self?.task = nil
            }
        }
    }

    private func run() async {
        await MediaLibrary.shared.ready()
        // Repeats while there is something new to fetch; ends because every
        // pass either shrinks the pending set or grows `failed`.
        while ModSettings.shared.autoDownloadLibrary, !Task.isCancelled {
            let pending = pendingItems()
            guard !pending.isEmpty else { return }
            guard Self.hasRoom() else { return }
            NSLog("[AMR][autodl] downloading %d library song(s)", pending.count)
            // Small batches: each one persists its database writes at its end,
            // so a kill mid-library loses at most one batch's bookkeeping. One
            // rescan at the very end (a forced rescan per batch freezes the app).
            let size = 25
            for start in stride(from: 0, to: pending.count, by: size) {
                // Free space checked before EVERY batch: once per pass let a big
                // library fill the phone (review PR #7).
                guard Self.hasRoom() else { break }
                let batch = Array(pending[start..<min(start + size, pending.count)])
                await OfflineDownloadManager.shared.downloadBatch(
                    batch, label: "Library, \(pending.count - start) left",
                    refreshAfter: false, keepLatestOnly: false, automatic: true)
                if Task.isCancelled { break }
            }
            await MediaLibrary.shared.refresh(forceScan: true)
            if Task.isCancelled { return }
            // Anything still without a local copy failed: don't retry it now.
            for item in pending where !hasLocalCopy(item) { failed.insert(item.id) }
        }
    }

    /// Stop before the phone fills up; the next library change / foreground retries.
    private static func hasRoom() -> Bool {
        guard let free = try? URL(fileURLWithPath: NSHomeDirectory())
            .resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage else {
            return false   // unknown free space: don't risk it
        }
        if free <= minFreeBytes { NSLog("[AMR][autodl] paused: only %lld MB free", free / 1_000_000) }
        return free > minFreeBytes
    }

    private func hasLocalCopy(_ item: MediaItem) -> Bool {
        var ids = [item.id]
        if case .catalogTrack(_, let trackID, _) = item.source { ids.append(trackID) }
        return ids.contains { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }
    }

    /// Streamed songs from the library database and from every playlist that
    /// don't have a local copy yet, each once.
    private func pendingItems() -> [MediaItem] {
        var seen = Set<String>()
        var pending: [MediaItem] = []
        let optedOut = Set(FileDefaults.shared.stringArray(forKey: Self.optOutKey) ?? [])
        let manager = OfflineDownloadManager.shared
        func consider(_ item: MediaItem) {
            guard item.source.isCatalogTrack || item.source.isModuleTrack,
                  !item.isMusicVideo,
                  !failed.contains(item.id),
                  // Deleted from the library (a playlist copy brought them back),
                  // download removed by the user, or already downloading elsewhere.
                  !OfflineDownloadManager.isCancelled(item.id),
                  !optedOut.contains(item.id),
                  !manager.isDownloading(item.id),
                  seen.insert(item.id).inserted,
                  !hasLocalCopy(item) else { return }
            pending.append(item)
        }
        for album in MediaLibrary.shared.albums { album.tracks.forEach(consider) }
        for playlist in PlaylistStore.shared.playlists { playlist.items.forEach(consider) }
        return pending
    }
}
