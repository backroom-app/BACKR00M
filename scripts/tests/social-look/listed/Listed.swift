import SwiftUI

struct Listed: View {
    let preview: String
    var body: some View {
        Text(preview)
            .lineLimit(1)
            .background(Color.black)
    }
}
