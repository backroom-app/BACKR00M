import SwiftUI

struct Row: View {
    let canSwipe: Bool
    var body: some View {
        Text("Song").anchoredTip(TrackSwipeTip(), works: canSwipe)
    }
}
