import SwiftUI

struct CoverPick: View {
    let selected: Bool

    var body: some View {
        ZStack {
            Color.gray
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(selected ? Color.blue : Color.clear, lineWidth: 3)
        }
    }
}

struct RowPick: View {
    let selected: Bool

    var body: some View {
        HStack {
            Text("Disc 1")
            if selected { Image(icon: "checkmark") }
        }
    }
}
