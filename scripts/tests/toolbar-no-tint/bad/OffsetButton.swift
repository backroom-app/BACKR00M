import SwiftUI

struct OffsetButton: View {
    var timingOffset: Double
    var body: some View {
        Button {
        } label: {
            HStack(spacing: 2) {
                Image(systemName: "timer")
                Text("offset")
            }
            .foregroundStyle(abs(timingOffset) >= 0.05 ? Palette.pillIcon : .white)
        }
    }
}
