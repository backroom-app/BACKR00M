import Foundation

/// Why a song did not download: its kind (for the batch's toast) and the downloader's words (for the album's alert).
struct DownloadFailure: Codable, Sendable, Equatable {
    enum Kind: String, Codable, Sendable, Equatable {
        case notFound
        case outOfSpace
    }

    var kind: Kind
    var words: String

    static func of(domain: String, code: Int) -> Kind {
        switch (domain, code) {
        case (NSCocoaErrorDomain, CocoaError.Code.fileWriteOutOfSpace.rawValue), (NSPOSIXErrorDomain, Int(ENOSPC)):
            .outOfSpace
        default:
            .notFound
        }
    }
}

enum DownloadResume: Sendable, Equatable {
    case drop
    case batch
    case favoritesSong
}

enum DownloadPlan {
    static let previewText: Notice = "Music videos can't be downloaded: Apple only gives a 30-second preview."

    static func isPreviewOnly(_ item: MediaItem) -> Bool {
        item.isMusicVideo && !item.isTrackerStream
    }

    static func songs(_ items: [MediaItem]) -> [MediaItem] {
        items.filter { !isPreviewOnly($0) }
    }

    static func starting(_ ids: [String], running: Set<String>) -> [String] {
        var seen = running
        return ids.filter { seen.insert($0).inserted }
    }

    static func refusal(_ item: MediaItem) -> Notice? {
        isPreviewOnly(item) ? previewText : nil
    }

    static func resumeRoute(automatic: Bool?, favorites: Bool?) -> DownloadResume {
        if automatic == true { return .drop }
        return favorites == true ? .favoritesSong : .batch
    }

    static func offersModules(outOfSpace: Int) -> Bool {
        outOfSpace == 0
    }

    static func notice(failed: Int, outOfSpace: Int = 0, hasStreamingSource: Bool, automatic: Bool) -> Notice? {
        guard failed > 0, !automatic else { return nil }
        let songs: Notice = failed == 1 ? "1 song" : "\(failed) songs"
        if outOfSpace > 0 { return "\(songs) didn't download: your iPhone is out of space." }
        return hasStreamingSource
            ? "\(songs) couldn't be found to download. Tap to open Modules."
            : "No streaming source for \(songs). Tap to open Modules."
    }
}
