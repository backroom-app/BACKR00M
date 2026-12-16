import Foundation

enum ModuleLoadMark {
    static let froze = "It froze Backroom while it ran, so it wasn't loaded. Remove it, or add it again to try once more."

    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Modules", isDirectory: true)
    }

    static func file(for moduleID: String, in folder: URL) -> URL {
        folder.appendingPathComponent("\(moduleID).loading")
    }

    static func froze(_ moduleID: String, in folder: URL = folder) -> Bool {
        FileManager.default.fileExists(atPath: file(for: moduleID, in: folder).path)
    }

    static func mark(_ moduleID: String, in folder: URL = folder) {
        guard ModuleMoves.isSafeID(moduleID) else { return }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        _ = FileManager.default.createFile(atPath: file(for: moduleID, in: folder).path, contents: Data())
    }

    static func clear(_ moduleID: String, in folder: URL = folder) {
        guard ModuleMoves.isSafeID(moduleID) else { return }
        try? FileManager.default.removeItem(at: file(for: moduleID, in: folder))
    }
}
