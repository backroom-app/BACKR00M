import AppKit
import SwiftUI

struct UIFont {
    enum TextStyle { case body, caption1 }
    let pointSize: CGFloat
    static func preferredFont(forTextStyle style: TextStyle) -> UIFont {
        UIFont(pointSize: style == .body ? 17 : 12)
    }
}

struct MediaItem {
    var id = "song"
    var artworkURL: URL? = nil
    var displayTitle: String
    var displayArtist = "Artist"
    var isExplicit = true
    var duration: TimeInterval? = 200
}

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat
    var body: some View { Color.gray.frame(width: size, height: size) }
}

enum Palette { static let secondaryText = Color.gray }

extension View {
    func songLoading(_ id: String?) -> some View { self }
}
struct SongShown {
    enum Rating { case plain, explicit, cleaned }
    var rating = Rating.explicit
    var length: TimeInterval? = 200
}

enum SongLength { static func text(_ seconds: TimeInterval?) -> String? { "3:20" } }

@MainActor enum Seen { static var badge: CGRect = .null }

struct ExplicitBadge: View {
    var letter = "E"
    static func song(shown: SongShown?) -> ExplicitBadge { ExplicitBadge() }
    var body: some View {
        Color.white.frame(width: 11, height: 11)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("row")) } action: { Seen.badge = $0 }
    }
}

@main
struct SongRowBadgeTest {
    @MainActor static func main() {
        _ = NSApplication.shared
        let width: CGFloat = 370
        let titleStart: CGFloat = 48 + 12
        var failed = false
        func check(_ ok: Bool, _ what: String) {
            print(ok ? "ok   \(what)" : "FAIL \(what)")
            if !ok { failed = true }
        }
        func badge(_ title: String) -> CGRect {
            Seen.badge = .null
            let row = LibrarySongRow(song: MediaItem(displayTitle: title), shown: SongShown())
                .frame(width: width)
                .coordinateSpace(.named("row"))
            let host = NSHostingView(rootView: row)
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: width, height: 80),
                                  styleMask: [.borderless], backing: .buffered, defer: false)
            window.contentView = host
            for _ in 0..<8 {
                host.layoutSubtreeIfNeeded()
                RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            }
            return Seen.badge
        }
        let short = "Father"
        let natural = (short as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: 17)]).width
        let near = badge(short)
        let gap = near.minX - titleStart - natural
        check(gap >= 4 && gap <= 12, "the badge sits right after a short title (\(Int(gap.rounded())) points after it)")
        let far = badge(String(repeating: "A very long song title ", count: 5))
        check(!far.isNull && far.maxX <= width - 30 && far.minX > width / 2, "a long title keeps the badge on screen, before the song length (badge at \(far))")
        exit(failed ? 1 : 0)
    }
}
