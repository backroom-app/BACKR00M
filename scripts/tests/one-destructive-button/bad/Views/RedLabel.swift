import SwiftUI

struct RedLabelView: View {
    var body: some View {
        Button {
            erase()
        } label: {
            Text("Erase Everything")
                .foregroundStyle(.red)
        }
        .buttonStyle(.glassPill)
    }

    private func erase() {}
}
