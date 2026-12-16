import SwiftUI

struct CheckToolbar: ToolbarContent {
    @Binding var editing: Bool

    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            TopBarButton(systemName: "checkmark", label: "Finish Editing") {
                editing = false
            }
        }
    }
}
