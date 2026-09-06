import Foundation
import MediaPlayer
import UIKit

/// Controls the REAL device output volume by driving the hidden slider of an
/// offscreen `MPVolumeView` (the only public-ish way to set system volume —
/// `AVAudioSession.outputVolume` is read-only). Used so the Now Playing
/// volume bar spans the full 0...1 output range and audibly changes volume.
@MainActor
enum SystemVolume {
    private static var volumeSlider: UISlider?

    /// Whether we managed to find the system volume slider. Falls back to the
    /// AVPlayer's own volume otherwise.
    static var isAvailable: Bool {
        if volumeSlider != nil { return true }
        let volumeView = MPVolumeView(frame: CGRect(x: -1000, y: -1000, width: 1, height: 1))
        volumeView.isHidden = true
        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first,
              let window = windowScene.windows.first else {
            return false
        }
        window.addSubview(volumeView)
        volumeSlider = findSlider(in: volumeView)
        return volumeSlider != nil
    }

    static func set(_ value: Float) {
        guard isAvailable, let slider = volumeSlider else { return }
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
