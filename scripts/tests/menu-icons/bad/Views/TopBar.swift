import SwiftUI

struct TopBarScreen: View {
    var body: some View {
        Text("Album")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        LazyItems { topBarItems }
                    }
                }
            }
    }

    @ViewBuilder
    private var topBarItems: some View {
        Button {
        } label: {
            Label("Share", icon: "square.and.arrow.up")
        }
    }
}
