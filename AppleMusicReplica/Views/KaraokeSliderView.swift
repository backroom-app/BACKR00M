import SwiftUI

/// The karaoke mic slider (spoti.pw spec): a vertical slider whose MIDDLE is
/// the original song — drag BELOW it for karaoke (vocals dip toward the 20%
/// floor) and ABOVE it for vocals only (instruments fade to silence). The
/// custom drag bar exists because SwiftUI's rotated `Slider` fights the
/// scroll container's gestures; this is one `DragGesture` on one view.
struct KaraokeSliderView: View {
    @ObservedObject var controller: KaraokeController
    /// Accessibility height of the drag track.
    private let trackHeight: CGFloat = 190

    var body: some View {
        HStack(alignment: .center, spacing: 18) {
            zoneLabels
            slider
            zoneCaption
        }
        .padding(.vertical, 10)
        .sensoryFeedback(.impact(weight: .light), trigger: controller.isAtOriginalDetent)
    }

    /// The three zones, stacked to match the slider's travel.
    private var zoneLabels: some View {
        VStack(alignment: .trailing, spacing: 0) {
            zoneText("Vocals only", highlighted: zone == .vocalsOnly)
            Spacer(minLength: 0)
            zoneText("Original", highlighted: zone == .original)
            Spacer(minLength: 0)
            zoneText("Karaoke", highlighted: zone == .karaoke)
        }
        .frame(height: trackHeight)
    }

    private enum Zone { case vocalsOnly, original, karaoke }

    private var zone: Zone {
        let t = KaraokeGainMapping.snapped(value: controller.sliderValue)
        if t > 0 { return .vocalsOnly }
        if t < 0 { return .karaoke }
        return .original
    }

    private func zoneText(_ text: String, highlighted: Bool) -> some View {
        Text(text)
            .font(.system(size: 11, weight: highlighted ? .bold : .medium))
            .foregroundStyle(highlighted ? Color(hex: 0xFF003E) : .white.opacity(0.45))
    }

    private var slider: some View {
        GeometryReader { geo in
            let height = geo.size.height
            let width = geo.size.width
            // t ∈ [-1, +1] maps bottom→top; the handle's center rests at the
            // middle for the original song.
            let normalized = (controller.sliderValue + 1) / 2 // 0…1
            let handleY = (1 - normalized) * height
            ZStack {
                // Full track.
                Capsule()
                    .fill(.white.opacity(0.14))
                    .frame(width: 6, height: height)
                    .position(x: width / 2, y: height / 2)
                // Accent fill on the karaoke side (below the handle) — the
                // zone where vocals are actually being pulled down.
                Capsule()
                    .fill(Color(hex: 0xFF003E).opacity(controller.sliderValue < -0.001 ? 0.9 : 0.0))
                    .frame(width: 6, height: max(0, height - handleY))
                    .position(x: width / 2, y: (handleY + height) / 2)
                Circle()
                    .fill(.white)
                    .frame(width: 26, height: 26)
                    .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                    .position(x: width / 2, y: handleY)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let y = min(max(value.location.y, 0), height)
                        controller.sliderValue = (1 - y / height) * 2 - 1
                    }
            )
        }
        .frame(width: 44, height: trackHeight)
    }

    /// The live readout: what the slider means right now.
    private var zoneCaption: some View {
        VStack(alignment: .leading, spacing: 4) {
            switch controller.state {
            case .idle:
                Text("Karaoke")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
            case .preparing:
                Text("Separating vocals…")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            case .active:
                Text(zone == .original ? "Original song" : zone == .karaoke ? "Karaoke — singing over it" : "Vocals only")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                Text(zone == .karaoke
                     ? "Vocals at \(Int((KaraokeGainMapping.gains(slider: controller.sliderValue).vocalGain) * 100))%"
                     : zone == .vocalsOnly ? "Instruments faded out" : "Full mix")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
            if let notice = controller.notice {
                Text(notice)
                    .font(.system(size: 10))
                    .foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
