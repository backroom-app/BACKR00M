import Foundation

enum DownloadLive {
    static let artSide = 48
    static let artLimit = 2048

    static func shows(total: Int, automatic: Bool) -> Bool {
        false
    }

    static func count(done: Int, failed: Int, of total: Int) -> String {
        ""
    }

    static func progress(done: Int, failed: Int, of total: Int) -> Double {
        0
    }

    static func isOver(done: Int, failed: Int, of total: Int) -> Bool {
        false
    }

    static func ending(done: Int, failed: Int, of total: Int) -> String {
        ""
    }

    static func keepsArt(bytes: Int) -> Bool {
        false
    }
}
