import Foundation

enum ErrorNotice {
    static func text(_ error: any Error) -> String? {
        guard !error.isCancellation else { return nil }
        let text = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    static func text(_ error: any Error, _ wrap: (String) -> String) -> String? {
        text(error).map(wrap)
    }
}
