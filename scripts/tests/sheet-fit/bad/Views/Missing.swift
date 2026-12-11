import SwiftUI

struct MissingScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Artist")
            .sheet(isPresented: $shown) { PlainSheet() }
    }
}

struct PlainSheet: View {
    var body: some View {
        NavigationStack { List { Text("Group name") } }
    }
}
