import Foundation
import Combine
import Observation
import os

@MainActor
enum AlbumDownloads {
    static func isStream(_ item: MediaItem) -> Bool {
        item.source.isStream
    }

    static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus {
        TrackDownloadStatus.of(id: id, isLocal: isLocal, skipped: skipped, job: job, saved: saved)
    }

    static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus] {
        items.map { TrackDownloadStatus.of(item: $0, job: job, saved: saved) }
    }

    private static func job(_ id: String) -> DownloadJobSnapshot? {
        LibraryState.shared.downloads[id]
    }

    nonisolated static func saved(_ id: String) -> Bool {
        OfflineDownloadManager.localURL(forRemoteID: id) != nil || OfflineDownloadManager.fallbackMatchURL(forRemoteID: id) != nil
    }

    nonisolated static func isSaved(_ item: MediaItem) -> Bool {
        item.remoteIDs.contains(where: saved)
    }

    nonisolated static func savedFile(for item: MediaItem) -> URL? {
        item.remoteIDs.lazy.compactMap(OfflineDownloadManager.localURL(forRemoteID:)).first
            ?? item.remoteIDs.lazy.compactMap(OfflineDownloadManager.fallbackMatchURL(forRemoteID:)).first
    }

    static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase {
        AlbumDownloadSummary.phase(statuses(items))
    }

    static func failure(_ items: [MediaItem]) -> String? {
        AlbumDownloadSummary.failure(statuses(items))
    }

    static func fraction(_ items: [MediaItem]) -> Double {
        AlbumDownloadSummary.fraction(statuses(items))
    }

    static func cancel(_ items: [MediaItem]) {
        let unfinished = zip(items, statuses(items)).filter { $0.1 != .offline }.map(\.0.id)
        OfflineDownloadManager.shared.cancel(ids: Set(unfinished))
    }

    enum Place {
        case library
        case favorites
    }

    static func download(_ items: [MediaItem], label: String) async {
        await OfflineDownloadManager.shared.downloadBatch(items, label: label)
    }

    @discardableResult
    static func downloadSong(_ item: MediaItem, into place: Place = .library, streamURL: URL? = nil) async -> URL? {
        let destination: DownloadDestination = place == .favorites ? .favorites : .library
        return await OfflineDownloadManager.shared.downloadSong(item, to: destination, resolvedStreamURL: streamURL)
    }

    static func file(for item: MediaItem) async -> URL? {
        if let saved = savedFile(for: item) { return saved }
        return await downloadSong(item)
    }

    static func resumeAtLaunch() async {
        await OfflineDownloadManager.shared.resumePendingBatches()
    }

    nonisolated static func ownFile(id: String) -> URL? {
        OfflineDownloadManager.localURL(forRemoteID: id)
    }

    nonisolated static func ownFiles() -> [String: String] {
        OfflineDownloadManager.loadRemap()
    }

    nonisolated private static let log = Logger(subsystem: "backroom", category: "Downloads")

    static func deleteOwnCopy(id: String) {
        defer { OfflineDownloadManager.forgetDownload(remoteID: id) }
        guard let copy = OfflineDownloadManager.localURL(forRemoteID: id),
              OfflineDownloadManager.isDownloadedCopy(localPath: copy.path) else { return }
        do {
            try FileManager.default.removeItem(at: copy)
            OfflineDownloadManager.forgetDownload(localPath: copy.path)
        } catch {
            log.error("Could not delete own copy \(copy.lastPathComponent, privacy: .private): \(SafeLog.error(error), privacy: .public) \(error.localizedDescription, privacy: .private)")
        }
    }

    static func hasOwnCopies(_ items: [MediaItem]) -> Bool {
        OwnCopies.exist(forIDs: items.map(\.id))
    }

    static func removeOwnCopies(_ items: [MediaItem]) async {
        await OwnCopies.remove(ids: items.map(\.id))
    }

    static func removeOwnCopies(ids: [String]) async {
        await OwnCopies.remove(ids: ids)
    }

    static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool {
        OwnCopies.deleteAlbum(album, files: files)
    }

    nonisolated static func downloadedVideoIDs() -> Set<String> {
        OfflineDownloadManager.downloadedMusicVideoIDs()
    }

    static func matchFromLibrary(for item: MediaItem) async -> URL? {
        guard let local = await OfflineDownloadManager.localFallback(for: item) else { return nil }
        if case .catalogTrack(_, let trackID, _) = item.source {
            OfflineDownloadManager.recordFallbackMatch(remoteID: trackID, localURL: local)
        }
        OfflineDownloadManager.recordFallbackMatch(remoteID: item.id, localURL: local)
        return local
    }

    nonisolated static func removedFromLibrary(ids: Set<String>) {
        OfflineDownloadManager.cancelDownloads(ids: ids)
        OfflineDownloadManager.forgetJobs(ids)
    }

    nonisolated static func addedToLibrary(ids: Set<String>) {
        OfflineDownloadManager.uncancel(ids: Array(ids))
    }

    static func mirror(_ manager: OfflineDownloadManager) {
        LibraryMirrors.hold([
            manager.$jobs.sink { jobs in
                MainActor.assumeIsolated { LibraryState.shared.apply(.downloads(snapshots(jobs))) }
            },
            manager.$activeBatchStatus.sink { line in
                MainActor.assumeIsolated { LibraryState.shared.apply(.downloadLine(line)) }
            },
        ])
    }

    private nonisolated static func snapshots(_ jobs: [String: OfflineDownloadManager.JobProgress]) -> [String: DownloadJobSnapshot] {
        jobs.mapValues { job in
            DownloadJobSnapshot(progress: job.progress, isCompleted: job.isCompleted,
                                failure: job.error.map { .init(kind: job.failure ?? .notFound, words: $0) })
        }
    }

    static var jobs: [String: DownloadJobSnapshot] {
        LibraryState.shared.downloads
    }

    @discardableResult
    nonisolated static func forget(ids: [String], moved: [URL]) -> [MediaItem] {
        let paths = moved.map(\.path)
        let all = ids + paths.flatMap(OfflineDownloadManager.remoteIDs(forLocalPath:))
        for id in all { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for path in paths { OfflineDownloadManager.forgetDownload(localPath: path) }
        return OfflineDownloadManager.takeRetiredStreamRows(matching: all)
    }

    static var batchLine: String? {
        LibraryState.shared.downloadLine
    }

    nonisolated static func waitingBatches() -> [DownloadBatchSnapshot] {
        OfflineDownloadManager.pendingBatches().map {
            DownloadBatchSnapshot(id: $0.id, label: $0.label, songCount: $0.items.count, automatic: $0.automatic == true)
        }
    }
}

@MainActor
final class DownloadAccessoryIDs: ObservableObject {
    @Published private(set) var ids: Set<String> = []
    private let saved: Set<String>

    init() {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            TouchLog.log(String(format: "album build accessory ids %.2f", (CFAbsoluteTimeGetCurrent() - started) * 1000))
        }
        #endif
        saved = Set(AlbumDownloads.ownFiles().keys)
        follow()
    }

    private func follow() {
        let next = withObservationTracking {
            saved.union(Self.ids(LibraryState.shared.downloads))
        } onChange: { [weak self] in
            Work.onMain { self?.follow() }
        }
        if next != ids { ids = next }
    }

    private static func ids(_ jobs: [String: DownloadJobSnapshot]) -> Set<String> {
        Set(jobs.filter { $0.value.failure == nil }.keys)
    }
}
