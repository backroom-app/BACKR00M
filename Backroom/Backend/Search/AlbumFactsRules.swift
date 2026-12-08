import Foundation

enum AlbumFactsRules {
    static func worthKeeping(notes: String?, artworkURL: String?) -> Bool {
        notes != nil || artworkURL != nil
    }
}
