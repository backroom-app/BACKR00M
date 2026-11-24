import SwiftUI

struct OnlineAlbumView: View {
    var tracks: [Int] = []
    var body: some View { Text("x") }
    private func start(shuffled: Bool) {
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        print(first)
    }
}
