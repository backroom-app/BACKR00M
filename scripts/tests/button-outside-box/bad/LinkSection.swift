import SwiftUI

struct LinkSectionSheet: View {
    var body: some View {
        Form {
            Section("Help at https://backd00r.app") {
                Button("Open") {}
                    .buttonStyle(.universal)
            }
        }
    }
}
