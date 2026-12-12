import Foundation

@MainActor
enum OwnCopies {
    private static func paths(forIDs ids: [String]) -> [String] {
        var paths: [String] = []
        for id in ids {
            var path: String?
            if id.hasPrefix("local.") {
                let local = String(id.dropFirst("local.".count))
                if OfflineDownloadManager.isDownloadedCopy(localPath: local) { path = local }
            }
            if path == nil, let url = OfflineDownloadManager.localURL(forRemoteID: id) {
                path = url.path
            }
            guard let path, !path.isEmpty, !paths.contains(path) else { continue }
            paths.append(path)
        }
        return paths
    }

    static func exist(forIDs ids: [String]) -> Bool {
        !paths(forIDs: ids).isEmpty
    }

    static func remove(ids: [String]) async {
        let paths = paths(forIDs: ids)
        var restoreIDs = ids
        for path in paths {
            restoreIDs.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
        }
        var removedPaths: [String] = []
        var emptiedFolders: [LibraryScanner.EmptiedFolder] = []
        for path in paths {
            guard path.contains("/Documents/") else { continue }
            guard let archived = try? LibraryScanner.archiveFile(at: URL(fileURLWithPath: path)) else { continue }
            removedPaths.append(path)
            emptiedFolders += [archived.emptiedFolder].compactMap { $0 }
            OfflineDownloadManager.forgetDownload(localPath: path)
        }
        EmptiedFolderPrompt.shared.offer(emptiedFolders)
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        AutoLibraryDownloader.optOut(ids: restoreIDs)
        let retired = OfflineDownloadManager.takeRetiredStreamRows(matching: restoreIDs)
        guard !retired.isEmpty || !removedPaths.isEmpty else { return }
        LibraryState.shared.apply(.downloadRemoved(restoring: retired))
    }

    static func deleteAlbum(_ album: LocalAlbum, files: [MediaItem]) -> Bool {
        var ids = album.tracks.map(\.id)
        for item in files {
            if let path = item.localFileURL?.path {
                ids.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
            }
        }
        let archived = LibraryScanner.archiveAlbum(tracks: files)
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
        guard !archived.moved.isEmpty else { return false }
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for item in archived.moved {
            if let path = item.localFileURL?.path {
                OfflineDownloadManager.forgetDownload(localPath: path)
            }
        }
        _ = OfflineDownloadManager.takeRetiredStreamRows(matching: ids)
        LibraryState.shared.apply(.albumDeleted(songIDs: Set(album.tracks.map(\.id))))
        return true
    }
}
