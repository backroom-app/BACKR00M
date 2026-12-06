import SwiftUI

struct SiteSheet: View {
    var body: some View {
        List {
            Section {
                Button("Site") { open("https://x.com") }
            }
            Section("About") {
                Text("Version 1")
            }
        }
    }

    func open(_ link: String) {}
}
