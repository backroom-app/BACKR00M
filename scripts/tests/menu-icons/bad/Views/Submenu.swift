import SwiftUI

struct SubmenuScreen: View {
    var body: some View {
        Text("Row")
            .contextMenu {
                Menu("Move to Album") {
                    Button("Album", icon: "square.stack") {}
                }
            }
    }
}
