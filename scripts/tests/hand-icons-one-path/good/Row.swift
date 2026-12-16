import SwiftUI
import UIKit

struct Row: View {
    var body: some View {
        VStack {
            Image(icon: "star.fill")
            Label("Pin", icon: "pin")
            Button("Share", icon: "square.and.arrow.up") {}
            Menu("More", icon: "ellipsis") { Text("x") }
            TopBarButton(systemName: "ellipsis", label: "More") {}
            AlbumMenuAction(title: "Rename", icon: "pencil") {}
        }
    }

    func glyph() -> UIImage? {
        UIImage.icon(systemName: "trash")
    }
}
