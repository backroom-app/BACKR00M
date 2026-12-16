import SwiftUI

extension View {
    func barAccessory<Accessory: View>(@ViewBuilder _ accessory: () -> Accessory) -> some View {
        modifier(BarAccessory(accessory: accessory()))
    }
}

private struct BarAccessory<Accessory: View>: ViewModifier {
    let accessory: Accessory
    @ObservedObject private var bar = MiniBarFrame.shared
    @State private var page: CGRect = .null

    func body(content: Content) -> some View {
        let insets = bar.lane.flatMap { BottomStack.insets(lane: $0, page: page) }
        let placed = insets ?? BottomStack.unplaced
        if insets == nil { content } else { content }
        content.overlay {
            accessory
                .frame(maxWidth: .infinity)
                .padding(.leading, placed.leading)
                .padding(.trailing, placed.trailing)
                .padding(.bottom, placed.bottom)
        }
    }
}
