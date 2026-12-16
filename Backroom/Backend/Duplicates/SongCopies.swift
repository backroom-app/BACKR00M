import Foundation

@MainActor
enum SongCopies {
    static func recordings() -> [[String]] {
        LibraryState.shared.sameRecordings()
    }

    static func of(_ id: String) -> [String] {
        recordings().first { $0.contains(id) } ?? [id]
    }
}
