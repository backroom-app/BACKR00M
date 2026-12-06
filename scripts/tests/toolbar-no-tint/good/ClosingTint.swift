import SwiftUI

struct ClosingTint: View {
    var body: some View {
        NavigationStack {
            Form {
                Text("a")
            }
            .navigationTitle("Closing")
        }.tint(nil)
    }
}

struct OneLineTint: View {
    var body: some View {
        NavigationStack { Text("b") }.tint(nil)
    }
}
