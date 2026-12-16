#if DEBUG
import Combine
import SwiftUI

enum EdgeGlass: String, CaseIterable, Identifiable {
    case today
    case regularRing
    case regularWideRing
    case regularFade
    case clearFade

    var id: String { rawValue }

    var label: String {
        switch self {
        case .today: "1 · Clear glass, ring up to 2 pt (today)"
        case .regularRing: "2 · Regular glass, ring up to 2 pt"
        case .regularWideRing: "3 · Regular glass, ring up to 3 pt"
        case .regularFade: "4 · Regular glass, fading in from the edge"
        case .clearFade: "5 · Clear glass, fading in from the edge"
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
    let side: CGFloat
    @ObservedObject private var pick = EdgeGlassPick.shared

    var body: some View {
        switch pick.edge {
        case .today:
            GlassRim(corner: corner, side: side).stock
        case .regularRing:
            ring(.regular, base: Design.Shared.pictureGlassRim)
        case .regularWideRing:
            ring(.regular, base: Design.Shared.pictureGlassRimWide)
        case .regularFade:
            fade(.regular)
        case .clearFade:
            fade(.clear)
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
    }

    @ViewBuilder private func ring(_ glass: Glass, base: CGFloat) -> some View {
        let width = Picture.rim(side, base: base)
        if width > 0 {
            Color.clear
                .glassEffect(glass, in: shape)
                .mask { GlassRimRing(corner: corner, width: width).fill(style: FillStyle(eoFill: true)) }
                .allowsHitTesting(false)
        }
    }

    @ViewBuilder private func fade(_ glass: Glass) -> some View {
        let band = Picture.rim(side, base: Design.Shared.pictureGlassFadeBand)
        if band > 0 {
            Color.clear
                .glassEffect(glass, in: shape)
                .mask {
                    shape
                        .strokeBorder(lineWidth: band)
                        .blur(radius: band / 2)
                }
                .allowsHitTesting(false)
        }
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
            Text("The glass along every picture's edge. Changes show at once everywhere. The rim narrows with small pictures and is gone below 24 pt. For trying looks on the phone until one is picked.")
        }
    }
}
#endif
