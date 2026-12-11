import SwiftUI

struct GoodView: View {
    @State private var confirm = false

    var body: some View {
        List {
            ListActionSection {
                DestructiveButton("Delete All") { confirm = true }
            }
            Menu("More", icon: "ellipsis") {
                Button("Delete", icon: "trash", role: .destructive) { confirm = true }
            }
            Button {
                confirm = true
            } label: {
                Image(icon: "trash")
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
            Text("Failed").foregroundStyle(.red)
        }
        .alert("Delete?", isPresented: $confirm) {
            Button("Delete", role: .destructive) {}
            Button("Cancel", role: .cancel) {}
        }
    }
}
