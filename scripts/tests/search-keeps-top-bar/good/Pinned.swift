import SwiftUI

struct Pinned: View {
    @State private var query = ""
    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) { PageTitleText(text: "Trackers") }
                    ToolbarItem(placement: .topBarTrailing) { TopBarButton(systemName: "ellipsis", label: "Settings") {} }
                }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always))
    }
}
