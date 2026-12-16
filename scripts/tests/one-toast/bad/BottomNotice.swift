import SwiftUI

struct BottomNotice: View {
    var body: some View {
        List { Text("Songs") }
            .floatingNoticeRow { Text("Saved") }
    }
}
