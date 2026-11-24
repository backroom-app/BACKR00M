import SwiftUI

extension View {
    func sheetHeights(_ detents: Set<PresentationDetent>) -> some View {
        let halfToFull = detents.count > 1 && detents.contains(.large)
        return presentationDetents(detents)
            .presentationDragIndicator(halfToFull ? .visible : .hidden)
    }
}
