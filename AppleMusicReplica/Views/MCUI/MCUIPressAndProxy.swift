import SwiftUI
import Combine

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
extension MCUI {
    class NowPlayingViewControllerProxy<A: NowPlayingController>: ObservableObject {
        var viewController: NowPlayingViewController<A>?                        // 0x1ce24c67c
    }
}
#endif
