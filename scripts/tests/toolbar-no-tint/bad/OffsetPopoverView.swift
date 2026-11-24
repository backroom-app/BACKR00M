import SwiftUI

struct OffsetPopoverView: View {
    var offset: Double
    var body: some View {
        VStack {
            Text("\(offset)")
                .foregroundStyle(Palette.pillIcon)
        }
    }
}
