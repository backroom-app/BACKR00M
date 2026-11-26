import SwiftUI

struct SearchPanelGrabber: View {
    static let height: CGFloat = 22
    @Binding var expanded: Bool

    var body: some View {
        Capsule()
            .fill(Palette.secondaryText)
            .frame(width: 36, height: 5)
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .tapZone(growBy: 8)
            .onTapGesture { set(!expanded) }
            .gesture(
                DragGesture(minimumDistance: 8)
                    .onEnded { value in
                        if value.translation.height > 24 { set(true) }
                        if value.translation.height < -24 { set(false) }
                    }
            )
    }

    private func set(_ value: Bool) {
        guard value != expanded else { return }
        TouchLog.log("search panel \(value ? "full screen" : "five rows")")
        withAnimation(.snappy(duration: 0.3)) { expanded = value }
    }
}
