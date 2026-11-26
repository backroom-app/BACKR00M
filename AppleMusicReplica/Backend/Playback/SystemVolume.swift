import Foundation
import MediaPlayer
import UIKit

@MainActor
enum SystemVolume {
    private static var volumeView: MPVolumeView?
    private static var volumeSlider: UISlider?

    private static func ensure() -> (MPVolumeView, UISlider)? {
        // Cached only while still attached: a slider left in a window that was
        // since replaced (launch-time window) stops tracking the system volume
        // and silently ignores set(), so rebuild it in the live window.
        if let view = volumeView, let slider = volumeSlider, view.window != nil {
            return (view, slider)
        }
        volumeView?.removeFromSuperview()
        volumeView = nil
        volumeSlider = nil
        let view = MPVolumeView(frame: CGRect(x: -2000, y: -2000, width: 1, height: 1))
        view.isHidden = true
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first,
              let window = windowScene.windows.first(where: \.isKeyWindow)
                ?? windowScene.windows.first else {
            return nil
        }
        window.addSubview(view)
        guard let slider = findSlider(in: view) else { return nil }
        volumeView = view
        volumeSlider = slider
        return (view, slider)
    }

    static var isAvailable: Bool {
        ensure() != nil
    }

    /// The device's CURRENT output volume in 0...1 (what the volume bar
    /// should show before the user touches it). -1 when unavailable.
    static var current: Float {
        guard let (_, slider) = ensure() else { return -1 }
        return slider.value
    }

    static func set(_ value: Float) {
        guard let (_, slider) = ensure() else { return }
        slider.value = min(max(value, 0), 1)
    }

    private static func findSlider(in view: UIView) -> UISlider? {
        if let slider = view as? UISlider { return slider }
        for subview in view.subviews {
            if let found = findSlider(in: subview) { return found }
        }
        return nil
    }
}
