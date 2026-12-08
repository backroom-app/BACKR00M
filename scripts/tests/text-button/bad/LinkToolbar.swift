import SwiftUI

struct LinkToolbar: View {
    var body: some View {
        VStack {
            Text("About")
                .toolbar {
                    ToolbarItem { Link("Help", destination: URL(string: "https://joinbackroom.app")!) }
                }
            Button("Sign out") {}
        }
    }
}
