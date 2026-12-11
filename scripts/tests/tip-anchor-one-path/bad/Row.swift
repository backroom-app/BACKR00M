import SwiftUI

struct Row: View {
    var body: some View {
        Text("Song").popoverTip(TrackSwipeTip(), arrowEdge: .top)
    }
}
