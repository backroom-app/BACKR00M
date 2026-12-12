import Foundation

enum DownloadPlan {
    struct Notice: Equatable {
        let text: String
        let opensModules: Bool
    }

    static func isPreviewOnly(_ item: MediaItem) -> Bool {
        item.isMusicVideo && !item.isTrackerStream
    }

    static func split(_ items: [MediaItem]) -> (songs: [MediaItem], previews: [MediaItem]) {
        (items.filter { !isPreviewOnly($0) }, items.filter(isPreviewOnly))
    }

    static func notice(failed: Int, hasStreamingSource: Bool) -> Notice? {
        guard failed > 0 else { return nil }
        let songs = failed == 1 ? "1 song" : "\(failed) songs"
        let text = hasStreamingSource
            ? "\(songs) couldn't be found to download. Tap to open Modules."
            : "No streaming source for \(songs). Tap to open Modules."
        return Notice(text: text, opensModules: true)
    }
}
