import SwiftUI

struct BlackBlock: View {
    var body: some View {
        ScrollView { Text("Messages") }
            .background {
                Color.black
                    .ignoresSafeArea()
            }
    }
}
