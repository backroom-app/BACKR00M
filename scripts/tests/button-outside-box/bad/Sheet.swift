import SwiftUI

struct PasteSheet: View {
    @State private var text = ""
    var body: some View {
        Form {
            Section("Paste") {
                TextEditor(text: $text)
                Button("Save") {}
                    .buttonStyle(.glassPill)
            }
        }
    }
}
