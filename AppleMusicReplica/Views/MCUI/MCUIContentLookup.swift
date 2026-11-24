import SwiftUI
import UIKit
import Combine
import os

#if MCUI_NEEDS_MCUI
extension MCUI {
    // 0x1ce23d150
    struct ContentLookup<A: Hashable, B: View> {
        let firstItemID: A?                                                                    // 0x1ce23d150
        let lookup: @MainActor (A) -> B

        // 0x1cdfd5bb4
        @MainActor func fn_1cdfd5bb4(_ id: A) -> B { lookup(id) }
    }
}
#endif
