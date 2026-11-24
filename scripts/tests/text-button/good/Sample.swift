import SwiftUI

struct Sample: View {
    var body: some View {
        List {
            Button("Sign out", role: .destructive) {}
                .buttonStyle(.universal)
        }
        .toolbar {
            ToolbarItem { Button("Done") {} }
        }
        .alert("Sure?", isPresented: .constant(true)) {
            Button("OK") {}
        }
    }
}
