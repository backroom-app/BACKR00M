import Foundation

enum ModuleLoadMark {
    static let froze = "It froze Backroom while loading, so it wasn't loaded. Remove it, or add it again to try once more."

    static func file(for moduleID: String, in folder: URL) -> URL {
        folder.appendingPathComponent("\(moduleID).loading")
    }
}
