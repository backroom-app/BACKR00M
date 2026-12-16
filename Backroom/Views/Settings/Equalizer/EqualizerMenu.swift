import SwiftUI
import UIKit

@MainActor
enum EqualizerMenu {
    static func menu() -> UIMenu {
        let eq = Equalizer.shared
        let toggle = UIAction(title: eq.state.on ? "Turn Off" : "Turn On",
                              image: UIImage.icon(systemName: eq.state.on ? "power.circle.fill" : "power.circle")) { _ in
            eq.update { $0.on.toggle() }
        }
        let presets = eq.state.presets.map { preset in
            UIAction(title: preset.name, image: UIImage.icon(systemName: "slider.horizontal.3"),
                     state: eq.state.presetID == preset.id ? .on : .off) { _ in
                eq.update {
                    $0.choose(preset.id)
                    $0.on = true
                }
            }
        }
        let open = UIAction(title: "Equalizer Settings", image: UIImage.icon(systemName: "gearshape")) { _ in
            HostedSheet.present(EqualizerSheet())
        }
        return UIMenu(title: "Equalizer", image: UIImage.icon(systemName: "slider.vertical.3"), children: [
            UIMenu(options: .displayInline, children: [toggle]),
            UIMenu(options: .displayInline, children: presets),
            UIMenu(options: .displayInline, children: [open]),
        ])
    }
}

struct EqualizerSheet: View {
    var body: some View {
        NavigationStack {
            EqualizerScreen()
        }
        .tint(nil)
        .fittedSheetHeights()
    }
}
