import Foundation

@MainActor
enum AlbumDownloads {
    static func isStream(_ item: MediaItem) -> Bool {
        item.source.isStream
    }

    static func statuses(_ items: [MediaItem]) -> [TrackDownloadStatus] {
        let jobs = OfflineDownloadManager.shared.jobs
        return items.map { item in
            let job = jobs[item.id].map {
                DownloadJobSnapshot(progress: $0.progress, isCompleted: $0.isCompleted, error: $0.error)
            }
            let offline = !isStream(item) || OfflineDownloadManager.localURL(forRemoteID: item.id) != nil
            return TrackDownloadStatus.make(isOffline: offline, job: job)
        }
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
