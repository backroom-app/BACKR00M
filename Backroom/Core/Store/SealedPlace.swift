import Foundation

struct SealedPlace: Sendable {
    let folder: URL

    static let live = SealedPlace(
        folder: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Sealed", isDirectory: true))

    func url(_ name: String) -> URL {
        folder.appendingPathComponent(name)
    }

    func backupURL(_ name: String) -> URL {
        folder.appendingPathComponent("backup", isDirectory: true).appendingPathComponent(name)
    }

    func adopt(_ name: String, movingFrom old: URL, backup oldBackup: URL) -> (url: URL, backupURL: URL) {
        keepOutOfBackups()
        let main = url(name)
        let copy = backupURL(name)
        guard Self.move(old, to: main) else { return (old, oldBackup) }
        _ = Self.move(old.appendingPathExtension("unreadable"), to: main.appendingPathExtension("unreadable"))
        _ = Self.move(oldBackup, to: copy)
        return (main, copy)
    }

    private func keepOutOfBackups() {
        var folder = folder
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? folder.setResourceValues(values)
    }

    private static func move(_ old: URL, to new: URL) -> Bool {
        let fm = FileManager.default
        guard fm.fileExists(atPath: old.path) else { return true }
        if fm.fileExists(atPath: new.path) {
            try? fm.removeItem(at: old)
            return true
        }
        do {
            try fm.createDirectory(at: new.deletingLastPathComponent(), withIntermediateDirectories: true)
            try fm.moveItem(at: old, to: new)
            return true
        } catch {
            return false
        }
    }
}
