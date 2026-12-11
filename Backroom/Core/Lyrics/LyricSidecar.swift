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
        guard let walk = files.enumerator(atPath: music.path) else { return 0 }
        var found: [String] = []
        for case let path as String in walk {
            let file = URL(fileURLWithPath: path, relativeTo: music)
            if file.lastPathComponent.hasPrefix(".") || file.lastPathComponent == backup.lastPathComponent {
                walk.skipDescendants()
            } else if file.pathExtension.lowercased() == "lrc" {
                found.append(path)
            }
        }
        return found.filter { path in
            let target = backup.appendingPathComponent(path)
            do {
                try files.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
                try files.moveItem(at: music.appendingPathComponent(path), to: target)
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
