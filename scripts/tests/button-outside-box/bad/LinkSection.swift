import SwiftUI

struct LinkSectionSheet: View {
    var body: some View {
        Form {
            Section("Help at https://joinbackroom.app") {
                Button("Open") {}
                    .buttonStyle(.universal)
            }
        }
    }
}
