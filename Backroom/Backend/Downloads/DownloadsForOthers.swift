import Combine
import Foundation

extension AlbumDownloads {
    nonisolated static func libraryCopy(of item: MediaItem) -> URL? {
        OfflineDownloadManager.libraryURL(forRemoteID: item.id)
    }

    nonisolated static func twinSong(_ item: MediaItem) -> LibraryTwin.Song {
        OfflineDownloadManager.twinSong(item)
    }

    nonisolated static func countsAsDuplicate(isVideo: Bool) -> Bool {
        DownloadedVideos.countsAsDuplicate(isVideo: isVideo)
    }

    static func startAutoDownloads() {
        AutoLibraryDownloader.shared.start()
    }

    /// Ids an album page marks as downloaded or downloading: the saved downloads (read once, when asked) plus every
    /// job that has not failed; publishes only when that set changes.
    static func accessoryIDs() -> AnyPublisher<Set<String>, Never> {
        let saved = Set(OfflineDownloadManager.loadRemap().keys)
        return OfflineDownloadManager.shared.$jobs
            .map { jobs in saved.union(jobs.filter { $0.value.error == nil }.keys) }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    static func progress(of id: String) -> AnyPublisher<Double, Never> {
        OfflineDownloadManager.shared.$jobs
            .compactMap { $0[id]?.progress }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    static func jobRows(title: (String) -> String) -> [DownloadJobRows.Row] {
        DownloadJobRows.shown(jobs, title: title)
    }
}
