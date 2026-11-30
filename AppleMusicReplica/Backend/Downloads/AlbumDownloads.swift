import Foundation

@MainActor
enum AlbumDownloads {
    static func isStream(_ item: MediaItem) -> Bool {
        item.source.isStream
    }

    static func status(id: String?, isLocal: Bool, skipped: Bool = false) -> TrackDownloadStatus {
        TrackDownloadStatus.of(id: id, isLocal: isLocal, skipped: skipped, job: { id in
            OfflineDownloadManager.shared.state(for: id).map {
                DownloadJobSnapshot(progress: $0.progress, isCompleted: $0.isCompleted, error: $0.error)
            }
        }, saved: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil })
    }

    static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus] {
        items.map { status(id: $0.id, isLocal: !isStream($0)) }
    }

    static func phase(_ items: [MediaItem]) -> AlbumDownloadPhase {
        AlbumDownloadSummary.phase(statuses(items))
    }

    static func fraction(_ items: [MediaItem]) -> Double {
        AlbumDownloadSummary.fraction(statuses(items))
    }

    static func cancel(_ items: [MediaItem]) {
        let unfinished = zip(items, statuses(items)).filter { $0.1 != .offline }.map(\.0.id)
        OfflineDownloadManager.shared.cancel(ids: Set(unfinished))
    }
}
