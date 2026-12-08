import SwiftUI

struct Sample: View {
    var body: some View {
        List {
            Button("Sign out", role: .destructive) {}
                .buttonStyle(.universal)
            Button(action: {}) { Text("Save") }
                .buttonStyle(.universal)
            Button {
            } label: {
                Text("Line").foregroundStyle(.white)
            }
            Button {
            } label: {
                Image(systemName: "star")
            }
        }
        .toolbar {
            ToolbarItem { Button("Done") {} }
        }
        .alert("Sure?", isPresented: .constant(true)) {
            Button("OK") {}
        }
    }
}
