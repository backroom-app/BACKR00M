import SwiftUI

struct ProfileScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Profile")
            .sheet(isPresented: $shown) {
                NavigationStack { List { Text("Favorites") } }
                    .sheetHeights([.medium, .large])
            }
    }
}
