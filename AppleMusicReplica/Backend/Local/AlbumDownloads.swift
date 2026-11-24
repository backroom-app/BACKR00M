import Foundation

@MainActor
enum AlbumDownloads {
    static func isStream(_ item: MediaItem) -> Bool {
        item.source.isCatalogTrack || item.source.isModuleTrack
    }

    static func hasStreams(_ items: [MediaItem]) -> Bool {
        items.contains(where: isStream)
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
}
