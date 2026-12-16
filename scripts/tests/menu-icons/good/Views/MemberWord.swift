import SwiftUI

struct MemberWord: View {
    struct Item { var header: String? }
    let item: Item

    var body: some View {
        VStack {
            Text("Not in a menu")
            header
        }
    }

    private var header: some View {
        Text(item.header ?? "")
            .font(.body)
            .contextMenu {
                if let name = item.header {
                    Button(name, icon: "play.fill") {}
                }
            }
    }
}
