import Foundation

enum DownloadPlan {
    struct Notice: Equatable {
        let text: String
        let opensModules: Bool
    }

    static func split(_ items: [MediaItem]) -> (songs: [MediaItem], previews: [MediaItem]) {
        (items, [])
    }

    static func notice(failed: Int, hasStreamingSource: Bool) -> Notice? {
        nil
    }
}
