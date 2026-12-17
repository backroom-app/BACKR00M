import SwiftUI

struct Fine: View {
    private let gap: CGFloat = Design.Space.m
    private static let springResponse: CGFloat = 0.35
    var body: some View {
        VStack(spacing: Design.Space.l) {
            Text("Padding 12 and spacing: 8")
                .font(.system(size: Design.TextSize.body))
                .padding(.top, Design.Page.sectionTop)
                .padding(0)
                .frame(width: Design.Control.tap * 2, height: 44 * scale)
                .frame(maxWidth: .infinity)
            RoundedRectangle(cornerRadius: Design.Corner.card)
                .padding(.horizontal, -Design.List.side)
        }
    }
}
