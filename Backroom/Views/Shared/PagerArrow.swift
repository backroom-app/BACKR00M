import SwiftUI

struct PagerArrow: View {
    let icon: String

    var body: some View {
        Image(icon: icon)
            .font(.body.weight(.semibold))
            .seeThrough(Palette.rowDots)
    }
}
