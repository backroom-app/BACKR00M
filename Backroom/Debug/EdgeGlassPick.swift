#if DEBUG
import Combine
import SwiftUI

enum EdgeGlass: String, CaseIterable, Identifiable {
    case today
    case regularRing
    case regularWideRing
    case regularFade
    case clearFade
    case controlCenter

    var id: String { rawValue }

    var label: String {
        switch self {
        case .today: "1 · Clear glass, 2 pt ring (today)"
        case .regularRing: "2 · Regular glass, 2 pt ring"
        case .regularWideRing: "3 · Regular glass, 3 pt ring"
        case .regularFade: "4 · Regular glass, fading in from the edge"
        case .clearFade: "5 · Clear glass, fading in from the edge"
        case .controlCenter: "6 · Control Center rim, light top-left and bottom"
        }
    }
}

@MainActor
final class EdgeGlassPick: ObservableObject {
    static let shared = EdgeGlassPick()
    static let key = "amr.debug.pictureEdge"

    @Published var edge: EdgeGlass {
        didSet { FileDefaults.shared.set(edge.rawValue, forKey: Self.key) }
    }

    private init() {
        edge = FileDefaults.shared.string(forKey: Self.key).flatMap(EdgeGlass.init(rawValue:)) ?? .today
    }
}

struct EdgeGlassPickRim: View {
    let corner: CGFloat
    @ObservedObject private var pick = EdgeGlassPick.shared

    var body: some View {
        switch pick.edge {
        case .today:
            GlassRim(corner: corner).stock
        case .regularRing:
            ring(.regular, width: Design.Shared.pictureGlassRim)
        case .regularWideRing:
            ring(.regular, width: Design.Shared.pictureGlassRimWide)
        case .regularFade:
            fade(.regular)
        case .clearFade:
            fade(.clear)
        case .controlCenter:
            sheen
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
    }

    private func ring(_ glass: Glass, width: CGFloat) -> some View {
        Color.clear
            .glassEffect(glass, in: shape)
            .mask { GlassRimRing(corner: corner, width: width).fill(style: FillStyle(eoFill: true)) }
            .allowsHitTesting(false)
    }

    private func fade(_ glass: Glass) -> some View {
        let band = Design.Shared.pictureGlassFadeBand
        return Color.clear
            .glassEffect(glass, in: shape)
            .mask {
                shape
                    .strokeBorder(lineWidth: band)
                    .blur(radius: band / 2)
            }
            .allowsHitTesting(false)
    }

    private var sheen: some View {
        let light = LinearGradient(
            stops: [
                .init(color: .black, location: 0),
                .init(color: .black.opacity(0.3), location: 0.5),
                .init(color: .black.opacity(0.85), location: 1),
            ],
            startPoint: .topLeading,
            endPoint: .bottom
        )
        return Color.clear
            .glassEffect(.regular, in: shape)
            .mask {
                GlassRimRing(corner: corner, width: Design.Shared.pictureGlassSheenRing)
                    .fill(light, style: FillStyle(eoFill: true))
            }
            .allowsHitTesting(false)
    }
}

struct EdgeGlassSections: View {
    @ObservedObject private var pick = EdgeGlassPick.shared

    var body: some View {
        Section {
            Picker("Picture Edge", selection: $pick.edge) {
                ForEach(EdgeGlass.allCases) { edge in
                    Text(edge.label).tag(edge)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } header: {
            Text("Picture edge")
        } footer: {
            Text("The glass along every picture's edge. Changes show at once everywhere. For trying looks on the phone until one is picked.")
        }
    }
}
#endif
