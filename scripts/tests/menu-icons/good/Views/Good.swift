import SwiftUI

struct GoodScreen: View {
    @State private var sort = 0
    @State private var on = false

    var body: some View {
        List {
            Text("Row")
                .contextMenu {
                    Button("Play", icon: "play.fill") {}
                    Button {
                    } label: {
                        Label("Share", icon: "square.and.arrow.up")
                    }
                    Button(action: {}) {
                        Label("Pin", icon: "pin")
                    }
                    Menu {
                        Button("Album", icon: "square.stack") {}
                    } label: {
                        Label("Move", icon: "arrow.right.circle")
                    }
                    Picker("Sort", selection: $sort) {
                        Text("Title").tag(0)
                    }
                    Toggle(isOn: $on) {
                        Label("Shuffle", icon: "shuffle")
                    }
                    GoodItem()
                    items
                }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "More") {
                    Label("me@example.com", menuIcon: "envelope.fill")
                    Section {
                        Button("Delete", menuIcon: "trash", role: .destructive) {}
                    } header: {
                        Text("Danger")
                    }
                    Button {
                    } label: {
                        Label {
                            Text("Remove")
                        } icon: {
                            Image(menuIcon: "trash", color: .red)
                        }
                    }
                }
            }
        }
    }

    private var items: some View {
        Button("Info", icon: "info.circle") {}
    }
}

struct GoodItem: View {
    var body: some View {
        Button("Unpin", icon: "pin.slash") {}
    }
}

final class GoodMenu {
    func make() -> UIMenu {
        UIMenu(children: [UIAction(title: "Play", image: UIImage(systemName: "play.fill")) { _ in }])
    }
}
