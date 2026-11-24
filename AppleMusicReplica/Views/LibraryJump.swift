import SwiftUI

@MainActor
final class LibraryJump: ObservableObject {
    static let shared = LibraryJump()
    @Published var page: TrackDestination?

    func open(_ destination: TrackDestination?) {
        TouchLog.log("library jump \(destination?.id ?? "found nothing")")
        guard let destination else { return }
        if NowPlayingHost.current == .native {
            NativeNowPlayingPresenter.shared.collapse()
        }
        AppRouter.shared.isPopupOpen = false
        AppRouter.shared.tab = .library
        page = destination
    }
}

struct LibraryJumpDestination: ViewModifier {
    @ObservedObject private var jump = LibraryJump.shared
    @Environment(\.pageNavigator) private var navigator

    func body(content: Content) -> some View {
        content.onChange(of: jump.page, initial: true) { _, next in
            guard let next, let navigator else { return }
            jump.page = nil
            if case .localAlbum(let album) = next {
                navigator.openAlbum(album, from: "recent:\(album.id)")
            } else {
                navigator.push(next.page)
            }
        }
    }
}
