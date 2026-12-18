import UIKit

extension MusicNPNowPlayingQueueViewController {
    // 0x10007b35c
    func presentClearHistoryAlert() {
        let alert = UIAlertController(title: nil, message: String(localized: "Are you sure you want to clear your history?"), preferredStyle: .alert)
        // 0x100300678
        alert.addAction(UIAlertAction(title: String(localized: "Clear"), style: .destructive) { [weak self] _ in
            self?.clearHistory()
        })
        alert.addAction(UIAlertAction(title: String(localized: "Cancel"), style: .cancel))
        present(alert, animated: true)
    }

    // 0x1002ed238
    func clearHistory() {
        MusicNPPlaybackHistoryPlaylist.shared.removeAllEntries()
    }

    // 0x1002e3aa0
    func removeHistoryItem(at indexPath: IndexPath, completion: @escaping (Bool) -> Void) {
        removeHistoryEntry(at: indexPath)
        DispatchQueue.main.async {
            completion(true)
        }
    }

    // 0x1002e3dbc
    func removeHistoryEntry(at indexPath: IndexPath) {
        guard let entry = _historyResponse?.entry(at: indexPath.item) else { return }
        MusicNPPlaybackHistoryPlaylist.shared.removeEntry(entry)
    }
}
