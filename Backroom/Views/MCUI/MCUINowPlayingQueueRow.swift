import SwiftUI

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce243068
    struct NowPlayingQueueRow<A: View, B: Equatable>: View, Equatable {
        let item: B
        let artwork: A
        let title: Text
        let subtitle: Text
        let artworkFallbackText: Text?
        let action: () -> Void
        @Environment(\.dynamicTypeSize.isAccessibilitySize) var isTextAccessibilitySize: Bool

        // 0x1ce08b50c
        init(item: B, artwork: () -> A, title: Text, subtitle: Text, artworkFallbackText: Text?, action: @escaping () -> Void) {
            _isTextAccessibilitySize = Environment(\.dynamicTypeSize.isAccessibilitySize)   // 0x1ce08b5b4, 0x1ce204808
            self.item = item   // 0x1ce08b604
            self.artwork = artwork()   // 0x1ce08b614
            self.title = title   // 0x1ce08b630
            self.subtitle = subtitle   // 0x1ce08b650
            self.action = action   // 0x1ce08b668
            self.artworkFallbackText = artworkFallbackText   // 0x1ce08b67c
        }

        // 0x1ce08e34c
        init(item: B, artwork: () -> A, title: Text, subtitle: Text, action: @escaping () -> Void) {
            self.init(item: item, artwork: artwork, title: title, subtitle: subtitle, artworkFallbackText: nil, action: action)   // 0x1ce08e470
        }

        // 0x1ce08dbf0, 0x1ce08b6cc
        var body: some View {
            let isNotTextAccessibilitySize = !isTextAccessibilitySize   // 0x1cdedae08, 0x1ce08b72c
            return Button(action: action) {   // 0x1d014c150
                fn_1ce08bb94(isNotTextAccessibilitySize)   // 0x1ce08c894
            }
        }

        // 0x1ce08bb94
        func fn_1ce08bb94(_ isNotTextAccessibilitySize: Bool) -> some View {
            HStack(alignment: .center, spacing: 12) {   // 0x1d0149640, 0x1d014c1b0
                fn_1ce08c8ac(isNotTextAccessibilitySize)   // 0x1ce08f5d4
            }
            .padding(.vertical, isTextAccessibilitySize ? 8 : 4)   // 0x1d014a7d0, 0x1cdedae08, 0x1d014ba00
            .accessibilityElement(children: .combine)   // 0x1d014a430, 0x1d014b5b0
            .contentShape(.hoverEffect, global_1e6364de0, eoFill: false)   // 0x1d016c6f0, 0x1ce08ded4, 0x1d014b0a0
            .hoverEffect(.automatic, isEnabled: true)   // 0x1cdeefac4, 0x1d014afa0
            .contentShape(.dragPreview, DragPreviewShape(), eoFill: false)   // 0x1d016c6d0, 0x1ce08f580, 0x1d014b0a0
        }

        // 0x1ce08c8ac
        @ViewBuilder
        func fn_1ce08c8ac(_ isNotTextAccessibilitySize: Bool) -> some View {
            if isNotTextAccessibilitySize {   // 0x1ce08cb9c
                artwork   // 0x1ce08cbc4
                    .frame(width: 48, height: 48, alignment: .center)   // 0x1d014c730, 0x1d014b8f0
                    .fn_1ce0a848c(MCUI.ArtworkCornerStyle(radius: 4, style: .circular), shadow: .none, innerStrokeWidth: 0.5)   // 0x1e01083c0, 0x1e79268a8, 0x1ce0a848c, 0x1cdece110
            }
            VStack(alignment: .center, spacing: 4) {   // 0x1d0149970, 0x1ce08cd94
                fn_1ce08cf20(isNotTextAccessibilitySize)   // 0x1ce08cdd0
            }
        }

        // 0x1ce08cf20
        @ViewBuilder
        func fn_1ce08cf20(_ isNotTextAccessibilitySize: Bool) -> some View {
            title   // 0x1ce08d230
                .font(global_1e6364e38)   // 0x1ce08e00c, 0x1d014ac10
                .fontWeight(isTextAccessibilitySize ? .semibold : .regular)   // 0x1cdedae08, 0x1d014a940, 0x1d014a930, 0x1d014ab30
                .dynamicTypeSize(..<DynamicTypeSize.accessibility2)   // 0x1e0107498, 0x1d013d450, 0x1d014b260
                .foregroundStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378290), highContrast: AnyShapeStyle(Color.primary)))   // 0x1cdfe7f30, 0x1d014be80, 0x1d01483f0
                .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d014c740, 0x1d0148e60
                .lineLimit(1)   // 0x1ce204d20
            Group {
                fn_1ce08da40(isNotTextAccessibilitySize)   // 0x1ce08d5d8
            }
            .font(.footnote)   // 0x1d014a9f0, 0x1ce204d50
            .dynamicTypeSize(..<DynamicTypeSize.accessibility3)   // 0x1e01074a0, 0x1d013d450, 0x1ce08f904, 0x1d014b260
            .foregroundStyle(MCUI.ContrastSensitiveShapeStyle(regularContrast: AnyShapeStyle(global_1e6378260.blendMode(.plusLighter)), highContrast: AnyShapeStyle(Color.secondary)))   // 0x1cdfe7f50, 0x1e010b4f8, 0x1d014beb0, 0x1d01483f0
            .frame(maxWidth: .infinity, alignment: .leading)   // 0x1d014c740, 0x1d0148e60
            .lineLimit(1)   // 0x1ce204d20
        }

        // 0x1ce08da40
        @ViewBuilder
        func fn_1ce08da40(_ isNotTextAccessibilitySize: Bool) -> some View {
            if !isNotTextAccessibilitySize {   // 0x1ce08da7c
                artworkFallbackText   // 0x1ce08daa8
            }
            subtitle   // 0x1ce08daf4
        }

        // 0x1ce08dbf4, 0x1ce08dbc0
        nonisolated static func == (lhs: NowPlayingQueueRow, rhs: NowPlayingQueueRow) -> Bool {
            lhs.item == rhs.item   // 0x1d013d450
        }
    }
}
#endif
