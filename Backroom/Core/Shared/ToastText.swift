import Foundation

enum ToastText {
    private static let cancelled: Set<String> = [
        "", "cancelled", "canceled",
        plain(URLError(.cancelled).localizedDescription),
        plain(CancellationError().localizedDescription),
    ]

    static func shows(_ text: String) -> Bool {
        !cancelled.contains(plain(text))
    }

    private static func plain(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "."))).lowercased()
    }
}
