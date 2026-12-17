import SwiftUI

struct FadingGlass: ToolbarContent {
    let hidden: Bool

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Text("Button")
        }
        .sharedBackgroundVisibility(hidden ? .hidden : .visible)
    }
}
