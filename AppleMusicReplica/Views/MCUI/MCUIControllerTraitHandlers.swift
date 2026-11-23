#if MCUI_NEEDS_NPVM
import UIKit
import SwiftUI

extension MCUI.NowPlayingViewController {
    // 0x1ce1b5660
    func fn_1ce1b5660(_ previousTraitCollection: UITraitCollection) {
        let lifecycle = nowPlayingController.viewModel.lifecycle         // 0x1ce1b5684
        guard lifecycle.transitionPhase == .expanded else { return }     // 0x1ce1b5754
        if traitCollection.userInterfaceStyle != previousTraitCollection.userInterfaceStyle {  // 0x1ce1b575c
            fn_1cdeec340(true)                                     // 0x1ce1b5794
        }
    }

    // 0x1ce1c19c8
    func fn_1ce1c19c8() {
        let artwork = nowPlayingController.viewModel.artwork             // 0x1ce1c19f8
        artwork.fn_1cded617c(traitCollection.accessibilityContrast)      // 0x1ce1c1a48
        setSystemGlass()                                                 // 0x1ce1c1a74
    }

    // 0x1ce1c1a8c
    func fn_1ce1c1a8c() {
        let artwork = nowPlayingController.viewModel.artwork             // 0x1ce1c1abc
        let isAccessibilityCategory = traitCollection.preferredContentSizeCategory.isAccessibilityCategory  // 0x1ce1c1b14
        artwork.fn_1cdeec1e4(isAccessibilityCategory)                    // 0x1ce1c1b48
    }
}

extension MCUI.NPVM.Artwork {
    // 0x1cded617c
    func fn_1cded617c(_ newContrast: UIAccessibilityContrast) {
        guard contrast != newContrast else { return }                    // 0x1cded61a0
        fn_1cded61ac(newContrast)
    }

    // 0x1cded61ac
    func fn_1cded61ac(_ newContrast: UIAccessibilityContrast) {
        unread_1cded6c74(newContrast, isAccessibilityTextSize)           // UNREAD 0x1cded6c74
        contrast = newContrast                                           // 0x1cded6294
    }

    // 0x1cdeec1e4
    func fn_1cdeec1e4(_ isAccessibilityCategory: Bool) {
        guard isAccessibilityTextSize != isAccessibilityCategory else { return }  // 0x1cdeec208
        fn_1cdeec214(isAccessibilityCategory)
    }

    // 0x1cdeec214
    func fn_1cdeec214(_ isAccessibilityCategory: Bool) {
        unread_1cded6c74(contrast, isAccessibilityCategory)              // UNREAD 0x1cded6c74
        isAccessibilityTextSize = isAccessibilityCategory                // 0x1cdeec2fc
    }

    // 0x1cded6c74
    func fn_1cded6c74(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        if let oldVideo = b as? MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment,
           let newVideo = a as? MCUI.NPVM.NowPlayingMPCVideoOutputArtworkTreatment,
           unread_1cdfcc588(oldVideo, newVideo),
           (newVideo.videoOffTreatment == nil) != (oldVideo.videoOffTreatment == nil) {
            fn_1cded6fb0(a, b, contrast, isAccessibilityTextSize)   // 0x1cded6fb0
        } else {
            fn_1cded7008(a, b, contrast, isAccessibilityTextSize)   // 0x1cded7008
        }
        if contrast == .normal || isAccessibilityTextSize {
            unread_1cded70cc(a, b, contrast, isAccessibilityTextSize)   // UNREAD 0x1cded70cc
        } else {
            fn_1cded722c(a, b, contrast, isAccessibilityTextSize)
        }
    }

    // UNREAD 0x1cdfcc588
    func unread_1cdfcc588(_ a: Any, _ b: Any) -> Bool {
        fatalError("UNREAD 0x1cdfcc588")
    }

    // 0x1cded6fb0
    func fn_1cded6fb0(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        if transition.context != .videoVisibilityChange {
            transition.context = .videoVisibilityChange
        }
    }

    // 0x1cded7008
    func fn_1cded7008(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        if transition.context == .videoVisibilityChange {
            transition.context = .none
        }
    }

    // UNREAD 0x1cded70cc
    func unread_1cded70cc(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        fatalError("UNREAD 0x1cded70cc")
    }

    // 0x1cded722c
    func fn_1cded722c(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment, _ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        unread_1cded722c_access()                                        // UNREAD 0x1cded722c
        if unread_1cded722c_flag() {                                     // UNREAD 0x1cded722c
            withAnimation(.spring(response: 0.25, dampingFraction: 1, blendDuration: 0), completionCriteria: .removed) {
                unread_1cded722c_animated(a, b)                          // UNREAD 0x1cded722c
            } completion: {
                self.unread_1cded722c_done()                                  // UNREAD 0x1cded722c
            }
        } else {
            unread_1cded722c_mutate(a, b)                                // UNREAD 0x1cded722c
        }
    }

    // UNREAD 0x1cded722c
    func unread_1cded722c_access() {
        fatalError("UNREAD 0x1cded722c")
    }

    // UNREAD 0x1cded722c
    func unread_1cded722c_flag() -> Bool {
        fatalError("UNREAD 0x1cded722c")
    }

    // UNREAD 0x1cded722c
    func unread_1cded722c_animated(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment) {
        fatalError("UNREAD 0x1cded722c")
    }

    // UNREAD 0x1cded722c
    func unread_1cded722c_done() {
        fatalError("UNREAD 0x1cded722c")
    }

    // UNREAD 0x1cded722c
    func unread_1cded722c_mutate(_ a: any MCUI.NPVM.NowPlayingArtworkTreatment, _ b: any MCUI.NPVM.NowPlayingArtworkTreatment) {
        fatalError("UNREAD 0x1cded722c")
    }

    // UNREAD 0x1cded6c74
    func unread_1cded6c74(_ contrast: UIAccessibilityContrast, _ isAccessibilityTextSize: Bool) {
        fatalError("UNREAD 0x1cded6c74")
    }
}
#endif
