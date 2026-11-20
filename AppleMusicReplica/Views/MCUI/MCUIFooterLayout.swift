import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    // 0x1ce2472f4
    struct NowPlayingFooterLayout {
        var layout: Layout                                                                     // UNREAD 0x1ce2472f4

        // 0x1ce247428
        enum Layout {
            case split(standard: Standard, large: Large)                                       // 0x1ce247428
            case single((EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID>) // UNREAD 0x1ce22ff48
        }

        // 0x1ce247310
        struct Standard {
            var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID> // UNREAD 0x1ce247310
        }

        // 0x1ce24732c
        struct Large {
            var leading: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID> // UNREAD 0x1ce24732c
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID> // UNREAD 0x1ce24732c
        }
    }
#endif
}
