import SwiftUI

extension View {
    func sheetHeights(_ detents: Set<PresentationDetent>) -> some View {
        let halfToFull = detents.count > 1 && detents.contains(.large)
        return presentationDetents(detents)
            .presentationDragIndicator(halfToFull ? .visible : .hidden)
    }
}

struct SheetBottomStack<Content: View, Footer: View>: View {
    var onFooterHeight: (CGFloat) -> Void = { _ in }
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: 0) {
            content
            footer
                .padding([.horizontal, .bottom], 10)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { onFooterHeight($0) }
        }
        .ignoresSafeArea(.container, edges: .bottom)
    }
}

@MainActor
enum Haptics {
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
