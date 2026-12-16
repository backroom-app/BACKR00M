import SwiftUI

struct CoverScreen: View {
    @State private var shown = false

    var body: some View {
        Text("Settings")
            .fullScreenCover(isPresented: $shown) { Text("Sign In") }
    }
}
