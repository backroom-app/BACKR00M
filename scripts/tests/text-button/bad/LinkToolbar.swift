import SwiftUI

struct LinkToolbar: View {
    var body: some View {
        VStack {
            Text("About")
                .toolbar {
                    ToolbarItem { Link("Help", destination: URL(string: "https://backd00r.app")!) }
                }
            Button("Sign out") {}
        }
    }
}
