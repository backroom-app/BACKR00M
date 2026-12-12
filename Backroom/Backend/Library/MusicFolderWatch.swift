import Foundation

@MainActor
final class MusicFolderWatch: NSObject, NSFilePresenter {
    static let shared = MusicFolderWatch()
    private var watch = MusicFolderWatchSwitch()

    nonisolated var presentedItemURL: URL? { DatabaseStore.folder }
    nonisolated var presentedItemOperationQueue: Work.Operations { Work.mainOperations }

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
