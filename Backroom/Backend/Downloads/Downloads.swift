import Foundation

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
        OfflineDownloadManager.shared.state(for: id).map {
            DownloadJobSnapshot(progress: $0.progress, isCompleted: $0.isCompleted, error: $0.error)
        }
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
}
