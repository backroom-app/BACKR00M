import SwiftUI

extension MCUI {
#if MCUI_NEEDS_MCUI
    // 0x1ce23cb7c
    struct NowPlayingMetadataAccessoryLayout {
        let layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>  // 0x1ce23cb7c
    }

    // 0x1ce23cc10
    struct MetadataAccessoryLayoutView<A: NowPlayingController>: View {
        @Environment(\.self) var environment
        let layout: (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>

        // 0x1cdfc9904
        init(layout: @escaping (EnvironmentValues) -> NowPlayingLayoutBuilder.Component<NowPlayingMetadataAccessoryID>) {
            _environment = Environment(\.self)   // 0x1ce1f6308, 0x1cdeb0b54
            self.layout = layout
        }

        // 0x1cdfc9d84
        var body: some View { unread_1cdfc9a38() }

        // UNREAD 0x1cdfc9a38
        func unread_1cdfc9a38() -> some View { fatalError("UNREAD 0x1cdfc9a38") }
    }
#endif
}
