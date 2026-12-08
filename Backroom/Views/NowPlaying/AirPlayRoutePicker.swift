import SwiftUI
import UIKit
import AVKit

// FIX(airplay): native route picker. Tapping it opens the system AirPlay
// menu automatically — no action closure needed.
struct AirPlayRoutePicker: UIViewRepresentable {
    /// The picker eats the touch, so its inner button reports press state for the glyph's dim.
    @Binding var pressed: Bool

    final class Coordinator: NSObject {
        var pressed: Binding<Bool>
        init(pressed: Binding<Bool>) { self.pressed = pressed }
        @objc func down() { pressed.wrappedValue = true }
        @objc func up() { pressed.wrappedValue = false }
    }

    func makeCoordinator() -> Coordinator { Coordinator(pressed: $pressed) }

    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView(frame: .zero)
        // shortcut: relies on AVRoutePickerView's private inner UIButton; if a future iOS drops it,
        // the glyph just stops dimming on press (the picker still works).
        DispatchQueue.main.async {
            guard let button = picker.subviews.compactMap({ $0 as? UIButton }).first else { return }
            button.addTarget(context.coordinator, action: #selector(Coordinator.down), for: .touchDown)
            button.addTarget(context.coordinator, action: #selector(Coordinator.up),
                             for: [.touchUpInside, .touchUpOutside, .touchCancel, .touchDragExit])
        }
        picker.activeTintColor = .white
        picker.tintColor = .white
        picker.backgroundColor = .clear
        // FIX(airplay): music app — prefer audio routes so picking the Mac
        // streams sound to its speakers instead of opening a video session.
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
