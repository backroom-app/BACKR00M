import SwiftUI

struct MissingTools: View {
    var body: some View {
        TopBarButton(systemName: "gearshape.typo", label: "Settings") {}
        TopBarButton(systemName: "plus", label: "New") {}
    }
}
