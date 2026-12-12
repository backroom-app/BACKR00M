import Foundation

struct LibraryArchive: Sendable {
    let moved: [MediaItem]
    let emptiedFolders: [EmptiedFolder]
}

struct EmptiedFolder: Equatable, Sendable {
    let url: URL
    let contents: [String]

    var name: String { url.lastPathComponent }

    var contentsSummary: String {
        let shown = contents.prefix(5).joined(separator: ", ")
        let more = contents.count - 5
        return more > 0 ? "\(shown) and \(more) more" : shown
    }

    var message: String {
        guard !contents.isEmpty else { return "Would you like to delete the now empty folder?" }
        return "Before you deleted these, this folder contained: \(contentsSummary). Would you like to delete the now empty folder?"
    }
}
