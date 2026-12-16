import SwiftUI

struct BlackUnderKeyboard: View {
    var body: some View {
        ScrollView { Text("Messages") }
            .safeAreaInset(edge: .bottom) { Text("Message") }
            .background { Color.black.ignoresSafeArea() }
    }
}
