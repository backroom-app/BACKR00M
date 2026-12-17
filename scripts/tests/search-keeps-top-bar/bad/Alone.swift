import SwiftUI

struct Alone: View {
    @State private var query = ""
    @State private var toolbarScrolledDown = false
    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        TopBarButton(systemName: "ellipsis", label: "Settings") {}
                            .opacity(toolbarScrolledDown ? 0 : 1)
                    }
                    .sharedBackgroundVisibility(toolbarScrolledDown ? .hidden : .visible)
                }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search")
    }
}
