import SwiftUI

struct GhostRow: View {
    @State private var choice = 0

    var body: some View {
        List {
            Section {
                Picker("Ghost mode", selection: $choice) {
                    Text("Off").tag(0)
                    Text("1 hour").tag(1)
                }
                .pickerStyle(.menu)
            }
            Picker("Icons", selection: $choice) {
                Text("Apple").tag(0)
            }
        }
    }
}
