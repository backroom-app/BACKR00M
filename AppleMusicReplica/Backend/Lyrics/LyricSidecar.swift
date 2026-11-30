import Foundation

enum LyricSidecar {
    static let label = "File"

    static func keepsAppCopy(source: String) -> Bool {
        source != label
    }

    static func userText(for audio: URL, type: String, appExport: String?) -> String? {
        let file = audio.deletingPathExtension().appendingPathExtension(type)
        guard let text = try? String(contentsOf: file, encoding: .utf8), text != appExport else { return nil }
        return text
    }
}
