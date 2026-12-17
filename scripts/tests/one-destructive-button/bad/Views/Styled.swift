import SwiftUI

struct StyledView: View {
    var body: some View {
        ListActionSection {
            Button("Reset to File Tags", role: .destructive) {
                reset()
            }
            .buttonStyle(.glassPill)
        }
    }

    private func reset() {}
}
