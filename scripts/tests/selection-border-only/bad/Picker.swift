import SwiftUI

struct CoverPick: View {
    let selected: Bool

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.gray
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(selected ? Color.blue : Color.clear, lineWidth: 3)
            if selected {
                Image(icon: "checkmark.circle.fill")
                    .background(Circle().fill(.black.opacity(0.65)))
            }
        }
    }
}
