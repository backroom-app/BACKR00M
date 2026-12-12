import Foundation

enum DownloadPlan {
    static let previewText = "Music videos can't be downloaded: Apple only gives a 30-second preview."

    static func isPreviewOnly(_ item: MediaItem) -> Bool {
        item.isMusicVideo && !item.isTrackerStream
    }

    static func songs(_ items: [MediaItem]) -> [MediaItem] {
        items.filter { !isPreviewOnly($0) }
    }

    static func refusal(_ item: MediaItem) -> String? {
        isPreviewOnly(item) ? previewText : nil
    }

    static func notice(failed: Int, hasStreamingSource: Bool, automatic: Bool) -> String? {
        guard failed > 0, !automatic else { return nil }
        let songs = failed == 1 ? "1 song" : "\(failed) songs"
        return hasStreamingSource
            ? "\(songs) couldn't be found to download. Tap to open Modules."
            : "No streaming source for \(songs). Tap to open Modules."
    }
}
