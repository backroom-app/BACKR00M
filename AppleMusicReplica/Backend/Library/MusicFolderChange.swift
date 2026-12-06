import Foundation

enum MusicFolderChange {
    static func matters(_ url: URL, in root: URL, audio: Set<String>, appFolders: [String]) -> Bool {
        let rootParts = root.standardizedFileURL.pathComponents
        let parts = url.standardizedFileURL.pathComponents
        guard parts.count > rootParts.count, Array(parts.prefix(rootParts.count)) == rootParts else { return false }
        let inside = parts.dropFirst(rootParts.count)
        guard let top = inside.first, !appFolders.contains(top) else { return false }
        guard !inside.contains(where: { $0.hasPrefix(".") }) else { return false }
        let ext = url.pathExtension.lowercased()
        return ext.isEmpty || audio.contains(ext) || url.hasDirectoryPath
            || (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) == true
    }
}
