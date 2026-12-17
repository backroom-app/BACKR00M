import SwiftUI

struct GhostRow: View {
    @State private var choice = 0

    var body: some View {
        List {
            Picker("Ghost mode", selection: $choice) {
                Text("Off").tag(0)
            }
            .pickerStyle(.menu)
            .tint(.white)
            Picker("Grid", selection: $choice) {
                Text("2").tag(2)
            }
            .pickerStyle(.segmented)
            Picker("Friends", selection: Binding(get: { choice }) { picked in
                choice = picked
            }) {
                Text("Everyone").tag(0)
            }
            .pickerStyle(.navigationLink)
            Menu {
                Picker("Sort", selection: $choice) {
                    Text("Newest").tag(0)
                }
            } label: {
                Text("Sort")
            }
            TopBarMenu(systemName: "arrow.up.arrow.down", label: "Sort") {
                Picker("Sort By", selection: $choice) {
                    Text("Title").tag(0)
                }
            }
        }
    }
}
