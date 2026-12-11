import SwiftUI

struct GoodRow: View {
    let name: String
    let state: SocialFriends.State
    let action: () -> Void

    var body: some View {
        HStack {
            TileLabel(text: name, font: .body, color: .white)
            SocialFriendButton(state: state, action: action)
            Button("Add to Favorites", icon: "star") {}
        }
        .background { Color.black.ignoresSafeArea() }
        .sheet(isPresented: .constant(false)) {
            Text(name).sheetHeights([.medium, .large])
        }
    }
}
