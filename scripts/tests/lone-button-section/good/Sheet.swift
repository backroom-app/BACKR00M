import SwiftUI

struct ImportSheet: View {
    var body: some View {
        Form {
            ListActionSection {
                Button {
                    print("import")
                } label: {
                    Label("Import File", systemImage: "doc")
                }
            }
            Section {
                TextField("Title", text: .constant(""))
                Button("Search") {}
            }
        }
    }
}
