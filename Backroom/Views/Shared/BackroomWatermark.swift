import SwiftUI

struct BackroomWatermark: View {
    static let shade = 0.35

    var body: some View {
        Text("BACKROOM")
            .font(.caption2.weight(.semibold))
            .tracking(Design.Shared.watermarkTracking)
            .foregroundStyle(Palette.secondaryText)
            .opacity(BackroomWatermark.shade)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
