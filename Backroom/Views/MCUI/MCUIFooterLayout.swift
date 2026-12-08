import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    // 0x1ce2472f4
    struct NowPlayingFooterLayout {
        var layout: Layout

        // 0x1ce247428
        enum Layout {
            case split(standard: Standard, large: Large)                                       // 0x1ce247428
            case single((EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID>) // 0x1ce22ff48
        }

        // 0x1ce247310
        struct Standard {
            var layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID>
        }

        // 0x1ce24732c
        struct Large {
            var leading: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID> // 0x1ce24732c
            var trailing: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingButtonID> // 0x1ce24732c
        }
    }

    // 0x1ce11a908
    static func fn_1ce11a908(_ values: [NowPlayingLayoutBuilder.Component<NowPlayingButtonID>.Value]) -> [NowPlayingButtonID] {
        var result: [NowPlayingButtonID] = []
        for value in values {
            switch value {
            case .group(let group):   // 0x1ce11a99c
                result.append(contentsOf: group)   // 0x1d013fa70
            case .single(let single):   // 0x1ce11a9a8
                result.append(contentsOf: [single])   // 0x1d013fa70
            }
        }
        return result
    }
#endif
}
