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

    static func progress(of id: String) -> AnyPublisher<Double, Never> {
        OfflineDownloadManager.shared.$jobs
            .compactMap { $0[id]?.progress }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }
}
