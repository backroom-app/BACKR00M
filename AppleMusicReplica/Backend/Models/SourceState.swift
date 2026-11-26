import Foundation

enum SourceState: Sendable {
    case localOnly
    case streamed

    static func downloadedPaths() -> Set<String> {
        Set(OfflineDownloadManager.loadRemap().values)
    }

    fileprivate static func keys(_ paths: Set<String>) -> Set<String> {
        Set(paths.map(DatabaseStore.canonicalLocalPath))
    }
}

extension MediaItem {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        sourceState(downloadedKeys: SourceState.keys(downloadedPaths))
    }

    fileprivate func sourceState(downloadedKeys: Set<String>) -> SourceState {
        guard let path = source.localFileURL?.path,
              !downloadedKeys.contains(DatabaseStore.canonicalLocalPath(path)) else { return .streamed }
        return .localOnly
    }
}

extension LocalAlbum {
    func sourceState(downloadedPaths: Set<String> = SourceState.downloadedPaths()) -> SourceState {
        let keys = SourceState.keys(downloadedPaths)
        guard !tracks.isEmpty,
              tracks.allSatisfy({ $0.sourceState(downloadedKeys: keys) == .localOnly })
        else { return .streamed }
        return .localOnly
    }
}
