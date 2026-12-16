import Foundation

enum DownloadLive {
    static let artSide = 48
    static let artLimit = 2048

    static func shows(total: Int, automatic: Bool) -> Bool {
        total > 0 && !automatic
    }

    static func count(done: Int, failed: Int, of total: Int) -> String {
        "\(min(done + failed, total)) of \(total)"
    }

    static func progress(done: Int, failed: Int, of total: Int) -> Double {
        guard total > 0 else { return 0 }
        return min(1, Double(done + failed) / Double(total))
    }

    static func isOver(done: Int, failed: Int, of total: Int) -> Bool {
        done + failed >= total
    }

    static func ending(done: Int, failed: Int, of total: Int) -> String {
        if done == 0 { return "Couldn't download" }
        if done < total { return "Downloaded \(done) of \(total)" }
        return total == 1 ? "Downloaded" : "Downloaded \(total) songs"
    }

    static func keepsArt(bytes: Int) -> Bool {
        bytes > 0 && bytes <= artLimit
    }
}
