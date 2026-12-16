import ActivityKit
import Foundation

struct DownloadActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var title: String
        var artist: String
        var done: Int
        var failed: Int
        var total: Int
        var art: Data?
        var ending: String?
    }

    var label: String
}
