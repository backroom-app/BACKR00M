import SwiftUI

#if MCUI_NEEDS_MCUI && MCUI_NEEDS_NPVM && MCUI_APPLE_INTERNAL
extension MCUI {
    // 0x1ce2431cc
    struct ListRowStyleModifier: ViewModifier {
        @Environment(\.layout) var layout: DeviceMetricsLayout?   // 0x1ce1f9a40

        // 0x1ce08ded0
        func body(content: Content) -> some View {
            fn_1ce08dc00(content)
        }

        // 0x1ce08dc00
        func fn_1ce08dc00(_ content: Content) -> some View {
            let separatorTint: Color   // 0x1cdeb2e54
            switch layout {
            case .compact?, .compactLandscape?:
                separatorTint = Color.clear   // 0x1ce08ddc0
            default:
                separatorTint = global_1e6378268   // 0x1ce08ddcc, 0x1cdfe7f64
            }
            return content
                .listRowInsets(EdgeInsets())   // 0x1ce08dd1c
                .listRowBackground(Color.clear)   // 0x1ce08dd70, 0x1d014c360
                .listRowSeparatorTint(separatorTint, edges: .all)   // 0x1d0148330, 0x1d0178150
                .listSectionSeparator(.hidden, edges: .bottom)   // 0x1d0148340, 0x1d014b600
        }
    }

    // 0x1ce2431a8
    struct DragPreviewShape: Shape {
        // 0x1ce08e02c
        func path(in rect: CGRect) -> Path {
            Path(roundedRect: CGRect(x: rect.minX, y: rect.minY, width: rect.width + 32, height: rect.height), cornerRadius: 8, style: .continuous)   // 0x1d014e610, 0x1d014e620, 0x1d014e630, 0x1d014e5c0, 0x1e01083b0, 0x1d0169810
        }
    }
}

// 0x1ce08ded4
let global_1e6364de0 = RoundedRectangle(cornerRadius: 8, style: .continuous).offset(x: -8, y: 0)   // 0x1d0148e00, 0x1e01083b0, 0x1ce2047f0

// 0x1ce08e00c
let global_1e6364e38 = Font.callout   // 0x1d014a9b0
#endif
