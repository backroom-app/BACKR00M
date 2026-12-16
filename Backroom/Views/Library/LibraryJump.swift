import SwiftUI

@MainActor
final class LibraryJump: ObservableObject {
    static let shared = LibraryJump()
    @Published var page: TrackDestination?

    func open(_ destination: TrackDestination?) {
        TouchLog.log("library jump \(destination?.id ?? "found nothing")")
        guard let destination else { return }
        NowPlayingClose.now()
        AppRouter.shared.tab = .library
        page = destination
    }
}

@MainActor
enum NowPlayingClose {
    static func now() {
        if NowPlayingHost.current == .native {
            NativeNowPlayingPresenter.shared.collapse()
        }
        if NowPlayingHost.current == .musicNP {
            MusicNPSession.shared.setOpen(false)
        }
        #if MCUI_LIVE
        if NowPlayingHost.current == .mcui {
            MCUISession.shared.setOpen(false)
        }
        #endif
        AppRouter.shared.isPopupOpen = false
    }
}

struct LibraryJumpDestination: ViewModifier {
    @ObservedObject private var jump = LibraryJump.shared

    func body(content: Content) -> some View {
        content.navigationDestination(item: $jump.page) { $0.page }
    }
}
