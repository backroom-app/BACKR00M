import SwiftUI

struct Insets: ViewModifier {
    @ObservedObject private var bar = MiniBarFrame.shared
    @State private var page: CGRect = .null

    func body(content: Content) -> some View {
        let insets = bar.lane.flatMap { BottomStack.insets(lane: $0, page: page) } ?? BottomStack.unplaced
        content.overlay {
            Button("Import") {}
                .padding(.leading, insets.leading)
                .padding(.trailing, insets.trailing)
        }
    }
}
