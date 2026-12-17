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
        guard let player = _playerResponse, player.queuePosition > 0 else { return }
        let remaining = Array(player.queue.dropFirst(min(player.queuePosition, player.queue.count)))
        player.setQueue(remaining, position: 0)
    }
}
