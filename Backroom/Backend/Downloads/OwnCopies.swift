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
        let owned = paths.filter { $0.contains("/Documents/") }
            .map { (path: $0, id: DatabaseStore.localID(URL(fileURLWithPath: $0))) }
        let archived = LibraryState.shared.archive(owned.compactMap { LibraryState.shared.song($0.id) })
        let emptiedFolders: [EmptiedFolder] = archived.emptiedFolders
        EmptiedFolderPrompt.shared.offer(emptiedFolders)
        let moved = Set(archived.moved.map(\.id))
        for file in owned where moved.contains(file.id) {
            OfflineDownloadManager.forgetDownload(localPath: file.path)
        }
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        AutoLibraryDownloader.optOut(ids: restoreIDs)
        let retired = OfflineDownloadManager.takeRetiredStreamRows(matching: restoreIDs)
        LibraryState.shared.apply(.addedToLibrary(retired))
    }

    static func forget(ids: [String], moved: [URL]) {
        var all = ids
        for file in moved {
            all.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: file.path))
        }
        for id in all { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for file in moved { OfflineDownloadManager.forgetDownload(localPath: file.path) }
        _ = OfflineDownloadManager.takeRetiredStreamRows(matching: all)
    }
}
