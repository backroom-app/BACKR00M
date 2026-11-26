import Foundation

enum SourceState: Sendable {
    case localOnly
    case streamed

    static func downloadedPaths() -> Set<String> {
        Set(OfflineDownloadManager.loadRemap().values)
    }
}

extension MediaItem {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        guard let path = source.localFileURL?.path, !downloadedPaths.contains(path) else { return .streamed }
        return .localOnly
    }
}

extension LocalAlbum {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        guard !tracks.isEmpty,
              tracks.allSatisfy({ $0.sourceState(downloadedPaths: downloadedPaths) == .localOnly })
        else { return .streamed }
        return .localOnly
    }
}
