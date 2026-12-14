import Combine
import Foundation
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

    /// The album mark's answers for statuses a screen already has (AlbumDownloadSummary, Core): the arrow, ring or
    /// check, the ring's fraction, what a tap does, and when a started download has settled.
    nonisolated static func phase(of statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase {
        AlbumDownloadSummary.phase(statuses)
    }

    nonisolated static func fraction(of statuses: [TrackDownloadStatus]) -> Double {
        AlbumDownloadSummary.fraction(statuses)
    }

    nonisolated static func shown(started: AlbumDownloadPhase?, _ statuses: [TrackDownloadStatus]) -> AlbumDownloadPhase {
        AlbumDownloadSummary.shown(started: started, statuses)
    }

    nonisolated static func started(_ started: AlbumDownloadPhase?, from old: AlbumDownloadPhase, to new: AlbumDownloadPhase) -> AlbumDownloadPhase? {
        AlbumDownloadSummary.started(started, from: old, to: new)
    }

    nonisolated static func tap(_ phase: AlbumDownloadPhase) -> AlbumDownloadTap {
        AlbumDownloadSummary.tap(phase)
    }

    /// A catalog music video that downloads only as Apple's 30-second preview (DownloadPlan, Core).
    nonisolated static func isPreviewOnly(_ item: MediaItem) -> Bool {
        DownloadPlan.isPreviewOnly(item)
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

    /// Feeds the downloader's jobs and status line into LibraryState (LibraryState.followDownloads), so a screen that
    /// asks this door redraws through LibraryState's observation. Started once by LibraryMirrors.start.
    private static var mirroring = false

    static func mirrorJobs() {
        guard !mirroring else { return }
        mirroring = true
        let manager = OfflineDownloadManager.shared
        LibraryState.followDownloads(manager.$jobs.map(snapshots), line: manager.$activeBatchStatus)
    }

    nonisolated private static func snapshots(_ jobs: [String: OfflineDownloadManager.JobProgress]) -> [String: DownloadJobSnapshot] {
        jobs.mapValues { DownloadJobSnapshot(progress: $0.progress, isCompleted: $0.isCompleted, failure: $0.failure) }
    }

    static var jobs: [String: DownloadJobSnapshot] {
        LibraryState.shared.downloads
    }

    /// The Queue status line, mirrored from the downloader the moment it changes (the same main-actor turn), so it
    /// clears when a batch ends and shows what resumeAtLaunch sets while a batch waits.
    static var batchLine: String? {
        LibraryState.shared.downloadLine
    }

    nonisolated static func waitingBatches() -> [DownloadBatchSnapshot] {
        OfflineDownloadManager.pendingBatches().map {
            DownloadBatchSnapshot(id: $0.id, label: $0.label, songCount: $0.items.count, automatic: $0.automatic == true)
        }
    }
}
