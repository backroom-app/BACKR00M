import Foundation
import MediaPlayer
import UIKit

@MainActor
enum SystemVolume {
    private static var volumeView: MPVolumeView?
    private static var volumeSlider: UISlider?

    private static func ensure() -> UISlider? {
        // Cached only while still attached: a slider left in a window that was
        // since replaced (launch-time window) stops tracking the system volume
        // and silently ignores set(), so rebuild it in the live window.
        if let view = volumeView, let slider = volumeSlider, view.window != nil {
            return slider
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
        guard let slider = findSlider(in: view) else {
            view.removeFromSuperview()
            return nil
        }
        volumeView = view
        volumeSlider = slider
        return slider
    }

    private static var isAvailable: Bool {
        ensure() != nil
    }

    static func prepare() {
        _ = ensure()
    }

    static var current: Float? {
        ensure()?.value
    }

    static func playerVolume(for volume: Float) -> Float {
        playerVolume(for: volume, systemSlider: isAvailable)
    }

    static func playerVolume(for volume: Float, systemSlider: Bool) -> Float {
        systemSlider ? 1 : volume
    }

    static func set(_ value: Float) {
        guard let slider = ensure() else { return }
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
