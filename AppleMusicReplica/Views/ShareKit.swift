import SwiftUI

/// Share-sheet presentation for menu actions. Menus run as UIKit actions, so
/// a SwiftUI ShareLink can't live inside them — present the system activity
/// controller from the attached scene's root instead.
enum ShareKit {
    // [any Sendable], not [Any]: every payload we share is a URL or a String,
    // and the Sendable constraint is what lets Swift 6 prove the handoff into
    // the MainActor-isolated UIActivityViewController is race-free (a bare
    // [Any] erases that proof and trips the data-race check at activityItems:).
    static func present(_ items: [any Sendable]) {
        guard !items.isEmpty else { return }
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        guard let root = scene?.keyWindow?.rootViewController else { return }
        let sheet = UIActivityViewController(
            activityItems: items.map { $0 as Any },
            applicationActivities: nil)
        // iPad requires a popover anchor; center on the root view.
        if let view = root.view {
            sheet.popoverPresentationController?.sourceView = view
            sheet.popoverPresentationController?.sourceRect =
                CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        root.present(sheet, animated: true)
    }

    /// Share payload for a catalog row: the vendor's own URL when the
    /// provider maps to one, falling back to a "Title — Artist" text card.
    static func items(for item: MediaItem) -> [any Sendable] {
        var link: URL?
        if case .catalogTrack(let provider, let trackID, _) = item.source {
            switch provider {
            case SearchProviderID.itunes.rawValue:
                link = URL(string: "https://music.apple.com/us/song/\(trackID)")
            case SearchProviderID.deezer.rawValue:
                link = URL(string: "https://www.deezer.com/track/\(trackID)")
            default:
                break
            }
        }
        if let link { return [link] }
        return ["\(item.title) — \(item.artistName)"]
    }
}
