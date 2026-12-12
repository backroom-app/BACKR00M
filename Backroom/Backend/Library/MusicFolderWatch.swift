import Foundation

@MainActor
final class MusicFolderWatch: MainQueueFilePresenter, NSFilePresenter {
    static let shared = MusicFolderWatch()
    private var watch = MusicFolderWatchSwitch()

    nonisolated var presentedItemURL: URL? { DatabaseStore.folder }

    func resume() {
        guard start(), watch.rescans(scannedOnce: MediaLibrary.shared.hasScannedOnce) else { return }
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
    }

    private func start() -> Bool {
        guard watch.turnOn() else { return false }
        NSFileCoordinator.addFilePresenter(self)
        return true
    }

    func stop() {
        guard watch.turnOff() else { return }
        NSFileCoordinator.removeFilePresenter(self)
    }

    nonisolated func presentedSubitemDidChange(at url: URL) {
        changed(url)
    }

    nonisolated func presentedSubitemDidAppear(at url: URL) {
        changed(url)
    }

    nonisolated func presentedSubitem(at oldURL: URL, didMoveTo newURL: URL) {
        changed(oldURL)
        changed(newURL)
    }

    nonisolated private func changed(_ url: URL) {
        guard MusicFolderChange.matters(url, in: DatabaseStore.folder, audio: LibraryScanner.supportedExtensions,
                                        appFolders: DatabaseStore.appFolderNames) else { return }
        Task { @MainActor in
            TouchLog.log("music folder changed: \(url.lastPathComponent)")
            await MediaLibrary.shared.refresh(forceScan: true)
        }
    }
}

extension MusicFolderWatch {
    static func contents(of folder: URL, isRoot: Bool) -> (folders: [URL], songFiles: [URL])? {
        guard let urls = try? FileManager.default.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return nil }
        let systemSkip: Set<String> = ["artwork", "archive", "lyrics", "flight", "snapshots"]
        var folders: [URL] = []
        var files: [URL] = []
        for url in urls {
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                if isRoot && systemSkip.contains(url.lastPathComponent.lowercased()) { continue }
                folders.append(url)
            } else if LibraryScanner.supportedExtensions.contains(url.pathExtension.lowercased()) {
                files.append(url)
            }
        }
        let byName: (URL, URL) -> Bool = {
            $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending
        }
        return (folders.sorted(by: byName), files.sorted(by: byName))
    }
}
