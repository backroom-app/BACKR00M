import SwiftUI

/// Share-sheet presentation for menu actions. Menus run as UIKit actions, so
/// a SwiftUI ShareLink can't live inside them — present the system activity
/// controller from the attached scene's root instead.
enum ShareKit {
    // [any Sendable], not [Any]: every payload we share is a URL or a String,
    // and the Sendable constraint is what lets Swift 6 prove the handoff into
    // the MainActor-isolated UIActivityViewController is race-free (a bare
    // [Any] erases that proof and trips the data-race check at activityItems:).
    @MainActor
    static func present(_ items: [any Sendable]) {
        guard !items.isEmpty else { return }
        guard var top = UIApplication.shared.appKeyWindow?.rootViewController else { return }
        while let presented = top.presentedViewController, !presented.isBeingDismissed { top = presented }
        let sheet = UIActivityViewController(
            activityItems: items.map { $0 as Any },
            applicationActivities: nil)
        if let view = top.view {
            sheet.popoverPresentationController?.sourceView = view
            sheet.popoverPresentationController?.sourceRect =
                CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        let hold = BarCover.hold()
        sheet.completionWithItemsHandler = { _, _, _, _ in Task { @MainActor in hold.release() } }
        top.present(sheet, animated: true)
    }

    @MainActor
    static func present(image: UIImage, link: URL) {
        guard let top = TopController.shown else { return }
        let sheet = UIActivityViewController(activityItems: [image, link], applicationActivities: nil)
        if let view = top.view {
            sheet.popoverPresentationController?.sourceView = view
            sheet.popoverPresentationController?.sourceRect =
                CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        let hold = BarCover.hold()
        sheet.completionWithItemsHandler = { _, _, _, _ in Task { @MainActor in hold.release() } }
        top.present(sheet, animated: true)
    }

    @MainActor
    static func song(_ item: MediaItem) {
        #if DEBUG
        FittedSheet.present { close in SongShareSheet(item: item, close: close) }
        #else
        present(items(for: item))
        #endif
    }

    static func songLink(_ item: MediaItem) -> URL? {
        catalogID(item).flatMap(BackroomLink.song)
    }

    static func catalogID(_ item: MediaItem) -> String? {
        guard case .catalogTrack(let provider, let trackID, _) = item.source,
              provider == SearchProviderID.itunes.rawValue else { return nil }
        return trackID
    }

    /// Share payload for a catalog row: the vendor's own URL when the
    /// provider maps to one, falling back to a "Title: Artist" text card.
    static func items(for item: MediaItem) -> [any Sendable] {
        var link: URL?
        if case .catalogTrack(let provider, let trackID, _) = item.source {
            switch provider {
            case SearchProviderID.itunes.rawValue:
                link = URL(string: "https://music.apple.com/us/song/\(trackID)")
            default:
                break
            }
        }
        if let link { return [link] }
        return [ShareText.card(item.title, item.artistName)]
    }
}

@MainActor
enum TopController {
    static var shown: UIViewController? {
        guard var top = UIApplication.shared.appKeyWindow?.rootViewController else { return nil }
        while let presented = top.presentedViewController, !presented.isBeingDismissed { top = presented }
        return top
    }
}
