import SwiftUI

struct OffsetPopover: View {
    var body: some View {
        HStack {
            Button("+0.1s") {}
                .buttonStyle(.universalSegment)
        }
        .arrowPopoverStyle(width: 290)
    }
}
