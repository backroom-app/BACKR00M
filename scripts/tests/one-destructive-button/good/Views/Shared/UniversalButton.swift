import SwiftUI

extension PrimitiveButtonStyle where Self == SolidGlassButtonStyle<Capsule> {
    static var solidRed: Self { SolidGlassButtonStyle(fill: Palette.destructive, text: .white, shape: Capsule()) }
}

struct DestructiveButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(role: .destructive, action: action) {
            Label(title, icon: "exclamationmark.triangle")
                .font(.body.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.solidRed)
    }
}
