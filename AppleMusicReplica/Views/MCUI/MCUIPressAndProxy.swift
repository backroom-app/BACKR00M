import SwiftUI
import Combine

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM
extension MCUI {
    class NowPlayingViewControllerProxy<A: NowPlayingController>: ObservableObject {
        weak var viewController: NowPlayingViewController<A>?                   // 0x1ce24c67c

        // 0x1ce1b3c54
        init() {}

        // 0x1ce1c1970
        init(viewController: NowPlayingViewController<A>) {
            self.viewController = viewController
        }
    }
}
#endif
