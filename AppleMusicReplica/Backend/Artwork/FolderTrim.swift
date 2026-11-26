import Foundation

enum FolderTrim {
    struct Entry: Equatable {
        let url: URL
        let size: Int
        let date: Date
    }

    static func evictions(_ entries: [Entry], limit: Int, keeping: (URL) -> Bool = { _ in false }) -> [URL] {
        []
    }
}
