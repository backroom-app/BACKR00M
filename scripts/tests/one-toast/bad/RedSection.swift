import SwiftUI

struct RedSection: View {
    @State private var error: String?

    var body: some View {
        Form {
            if let error { Section { Text(error).foregroundStyle(.red) } }
        }
    }
}
