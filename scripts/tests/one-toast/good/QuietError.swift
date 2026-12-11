import SwiftUI

struct QuietError: View {
    @State private var error: String?
    let subtitle: String?
    let deleteTitle: String

    var body: some View {
        List {
            if let subtitle {
                Text(subtitle).foregroundStyle(.secondary)
            }
            Button {} label: {
                Text(deleteTitle).foregroundStyle(.red)
            }
        }
        .toast($error)
    }
}
