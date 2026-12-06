import SwiftUI

struct TintedStack: View {
    var body: some View {
        NavigationStack {
            Form {
                Text("Tinted")
            }
            .navigationTitle("Tinted")
        }
        .tint(.blue)
    }
}
