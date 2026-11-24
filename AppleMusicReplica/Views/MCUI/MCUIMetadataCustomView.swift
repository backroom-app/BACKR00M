import SwiftUI

#if MCUI_NEEDS_MCUI
// 0x1cdf79e04
@ViewBuilder
@MainActor func fn_1cdf79e04<A: MCUI.NowPlayingController>(_ id: MCUI.NowPlayingLookupID, controller: A) -> some View {
    let provider = controller.viewProvider
    if let index = provider.ids.firstIndex(of: id) {
        provider.lookup.view(atIndex: index)
    }
}
#endif
