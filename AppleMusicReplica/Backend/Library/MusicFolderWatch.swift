import Foundation

@MainActor
final class MusicFolderWatch: NSObject, NSFilePresenter {
    static let shared = MusicFolderWatch()
    private var watching = false

    nonisolated var presentedItemURL: URL? { DatabaseStore.folder }
    nonisolated var presentedItemOperationQueue: OperationQueue { Work.mainOperations }

    func start() {
        guard !watching else { return }
        watching = true
        NSFileCoordinator.addFilePresenter(self)
    }

    func stop() {
        guard watching else { return }
        watching = false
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
