import Foundation

enum DownloadReuse {
    static func allowed(source: URL, into folder: URL, soundSame: Bool?) -> Bool {
        guard source.isFileURL else { return true }
        let home = folder.standardizedFileURL.path
        if source.standardizedFileURL.deletingLastPathComponent().path == home { return true }
        return soundSame == true
    }
}
