import SwiftUI

struct OffsetPopover: View {
    var body: some View {
        HStack {
            Button("+0.1s") {}
                .buttonStyle(PopoverStepButtonStyle())
        }
        .arrowPopoverStyle(width: 290)
    }
}
