import SwiftUI

struct ImportSheet: View {
    var body: some View {
        Form {
            Section {
                Button {
                    print("import")
                } label: {
                    Label("Import File", systemImage: "doc")
                }
            }
        }
    }
}
