import Foundation

enum LyricSidecar {
    static let label = "File"

    static func keepsAppCopy(source: String) -> Bool {
        source != label
    }

    static func hasAppCopy(beside audio: URL) -> Bool {
        FileManager.default.fileExists(atPath: file(beside: audio, type: "lrc").path)
    }

    static func setAsideAll(in music: URL, into backup: URL) -> Int {
        let files = FileManager.default
        guard let walk = files.enumerator(at: music, includingPropertiesForKeys: nil,
                                          options: [.skipsHiddenFiles, .producesRelativePathURLs]) else { return 0 }
        var found: [URL] = []
        for case let url as URL in walk {
            if url.lastPathComponent == backup.lastPathComponent { walk.skipDescendants() }
            if url.pathExtension.lowercased() == "lrc" { found.append(url) }
        }
        return found.filter { url in
            let target = backup.appendingPathComponent(url.relativePath)
            do {
                try files.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
                try files.moveItem(at: url, to: target)
                return true
            } catch {
                return false
            }
        }.count
    }

    static func userText(for audio: URL, type: String, appExport: String?) -> String? {
        guard let text = try? String(contentsOf: file(beside: audio, type: type), encoding: .utf8),
              text != appExport else { return nil }
        return text
    }

    private static func file(beside audio: URL, type: String) -> URL {
        audio.deletingPathExtension().appendingPathExtension(type)
    }
}
