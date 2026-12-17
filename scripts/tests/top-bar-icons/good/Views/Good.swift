import SwiftUI

struct GoodSheet: View {
    @State private var editing = false
    @State private var help = false

    var body: some View {
        NavigationStack {
            List {
                TopBarButton(systemName: editing ? "checkmark" : "pencil", label: "Edit", look: .blueGlass) {
                    editing.toggle()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {}
                }
                ToolbarItemGroup(placement: .topBarTrailing) {
                    TopBarButton(systemName: "plus", label: "New Playlist") {}
                        .popover(isPresented: $help) {
                            Label("Downloaded", icon: "arrow.down.circle")
                        }
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        Button("Share", icon: "square.and.arrow.up") {}
                        Label("Pin", icon: "pin")
                    }
                    TopBarCheckmark(label: "Save") {}
                }
            }
        }
    }
}
