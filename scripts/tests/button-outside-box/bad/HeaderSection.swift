import SwiftUI

struct HeaderSectionSheet: View {
    var body: some View {
        Form {
            Section(header: Text("Actions")) {
                Button("Save") {}
                    .buttonStyle(.universal)
            }
        }
    }
}
